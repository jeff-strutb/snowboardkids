# The race panel: what stands on the screen while riding: clocks, coins, laps,
# place, the held shot and item, and the markers that show who is how far.

.set noreorder
.set noat
.set nomacro

# @routine 80078430 PanelInit
# WHAT IT DOES: Loads the panel's pictures and chooses the panel for the coming
#   race.
# HOW: By the number of players, and for one player by the mode and the skill
#   game, which also set the clock that runs down. Either of lesson_tried and
#   lesson_shown brings the short panel instead.
# Entry: nothing. Exit: panel_kind the panel; the clocks at their start.
.section .text.PanelInit, "ax", @progbits
.globl PanelInit
PanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, 0x24                        # 0x00240000
    lui $a1, 0x25                        # 0x00250000
    addiu $a1, $a1, -0x3720
    addiu $a0, $a0, 0x5A80
    jal FileLoadPacked
     li $a2, 0x1F
    lui $v1, %hi(panel_kind)
    addiu $v1, $v1, %lo(panel_kind)
    li $t6, -0x1
    sh $t6, 0x0($v1)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    li $a0, 0x1
    lui $at, %hi(coin_frame)
    bne $a0, $v0, 5f
     sh $zero, %lo(coin_frame)($at)
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    li $a1, 0x2
    bne $v0, $zero, 1f
     li $t7, 0x4
    sh $zero, 0x0($v1)
1:
    bne $a1, $v0, 2f
     nop
    sh $t7, 0x0($v1)
2:
    bne $a0, $v0, 6f
     lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    li $t8, 0x5
    bne $v0, $zero, 3f
     li $t9, 0x6
    sh $t8, 0x0($v1)
3:
    bne $a0, $v0, 4f
     lui $t0, %hi(clock_down)
    sh $t9, 0x0($v1)
    lui $t1, %hi(course)
    lh $t1, %lo(course)($t1)
    lui $t3, %hi(shot_game_limits)
    addiu $t3, $t3, %lo(shot_game_limits)
    sll $t2, $t1, 2
    addu $t4, $t2, $t3
    lwl $at, 0x0($t4)
    lwr $at, 0x3($t4)
    addiu $t0, $t0, %lo(clock_down)
    sw $at, 0x0($t0)
4:
    bne $a1, $v0, 6f
     li $t7, 0x7
    sh $t7, 0x0($v1)
    lui $t8, %hi(trick_game_limit)
    lw $t8, %lo(trick_game_limit)($t8)
    lui $at, %hi(clock_down)
    b 6f
     sw $t8, %lo(clock_down)($at)
5:
    addiu $t9, $v0, -0x1
    sh $t9, 0x0($v1)
6:
    lui $t1, %hi(lesson_tried)
    lbu $t1, %lo(lesson_tried)($t1)
    lui $v0, %hi(clock_up)
    bne $t1, $zero, 7f
     addiu $v0, $v0, %lo(clock_up)
    lui $t2, %hi(lesson_shown)
    lbu $t2, %lo(lesson_shown)($t2)
    nop
    beq $t2, $zero, 8f
7:
     li $t3, 0x8
    sh $t3, 0x0($v1)
8:
    sb $zero, 0x0($v0)
    sb $zero, 0x1($v0)
    sh $zero, 0x2($v0)
    lui $at, %hi(lap_timed)
    lw $ra, 0x14($sp)
    sb $zero, %lo(lap_timed)($at)
    lui $at, %hi(time_up)
    sb $zero, %lo(time_up)($at)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80078568 PanelTrickGameDraw
# WHAT IT DOES: Draws the trick game's panel: the time left, the tricks and the
#   points.
# HOW: Text is printed to a buffer and drawn digit by digit. The clock blinks
#   below ten seconds. Up to nine tricks stand as a row of pictures, more as a
#   number.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelTrickGameDraw, "ax", @progbits
.globl PanelTrickGameDraw
PanelTrickGameDraw:
    addiu $sp, $sp, -0x60
    lui $v0, %hi(clock_down)
    addiu $v0, $v0, %lo(clock_down)
    lb $a2, 0x0($v0)
    sw $s4, 0x30($sp)
    sw $ra, 0x34($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $a0, 0x60($sp)
    bne $a2, $zero, 1f
     li $s4, 0xC
    lb $t6, 0x1($v0)
    lui $t7, %hi(frames_built)
    slti $at, $t6, 0xA
    beq $at, $zero, 1f
     nop
    lh $t7, %lo(frames_built)($t7)
    nop
    andi $t8, $t7, 0x1
    beq $t8, $zero, 1f
     nop
    li $s4, 0x10
1:
    lui $a1, %hi(D_800E1710)
    addiu $a1, $a1, %lo(D_800E1710)
    jal sprintf
     addiu $a0, $sp, 0x54
    andi $s3, $s4, 0xFFFF
    lui $s4, %hi(loaded_blocks)
    li $s1, 0x40
    addiu $s4, $s4, %lo(loaded_blocks)
    addiu $s0, $sp, 0x54
    addiu $s2, $sp, 0x56
2:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t0, $a3, 0xFFFF
    sra $t9, $a0, 16
    move $a0, $t9
    move $a3, $t0
    sw $s3, 0x10($sp)
    li $a1, 0x50
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 2b
     addiu $s1, $s1, 0x8
    lui $a2, %hi(clock_down+0x1)
    lb $a2, %lo(clock_down+0x1)($a2)
    lui $a1, %hi(D_800E1718)
    addiu $s1, $s1, 0x8
    addiu $a1, $a1, %lo(D_800E1718)
    jal sprintf
     addiu $a0, $sp, 0x54
    addiu $s0, $sp, 0x54
    addiu $s2, $sp, 0x56
3:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t2, $a3, 0xFFFF
    sra $t1, $a0, 16
    move $a0, $t1
    move $a3, $t2
    sw $s3, 0x10($sp)
    li $a1, 0x50
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 3b
     addiu $s1, $s1, 0x8
    lui $a2, %hi(clock_down+0x2)
    lh $a2, %lo(clock_down+0x2)($a2)
    lui $a1, %hi(D_800E1720)
    sra $t3, $a2, 8
    addiu $s1, $s1, 0x8
    move $a2, $t3
    addiu $a1, $a1, %lo(D_800E1720)
    jal sprintf
     addiu $a0, $sp, 0x54
    addiu $s0, $sp, 0x54
    addiu $s2, $sp, 0x56
4:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t5, $a3, 0xFFFF
    sra $t4, $a0, 16
    move $a0, $t4
    move $a3, $t5
    sw $s3, 0x10($sp)
    li $a1, 0x50
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 4b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, 0x50
    li $a1, 0x50
    move $a2, $v0
    li $a3, 0x36
    jal SpriteDrawRecoloured
     sw $s3, 0x10($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, 0x68
    li $a1, 0x50
    move $a2, $v0
    li $a3, 0x35
    jal SpriteDrawRecoloured
     sw $s3, 0x10($sp)
    lui $a2, %hi(riders+0x2C3)
    lb $a2, %lo(riders+0x2C3)($a2)
    nop
    slti $at, $a2, 0xA
    beq $at, $zero, 6f
     li $s1, -0x90
    blez $a2, 7f
     move $s2, $zero
5:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t6, $a0, 16
    li $t7, 0x1
    sw $t7, 0x10($sp)
    move $a0, $t6
    li $a1, -0x68
    move $a2, $v0
    jal SpriteDrawShrunk
     li $a3, 0x26
    lui $t8, %hi(riders+0x2C3)
    lb $t8, %lo(riders+0x2C3)($t8)
    addiu $s2, $s2, 0x1
    slt $at, $s2, $t8
    bne $at, $zero, 5b
     addiu $s1, $s1, 0x8
    b 7f
     nop
6:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, -0x84
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x26
7:
    lui $a2, %hi(riders+0x2C0)
    lh $a2, %lo(riders+0x2C0)($a2)
    lui $a1, %hi(D_800E1728)
    li $s1, 0x64
    addiu $a1, $a1, %lo(D_800E1728)
    jal sprintf
     addiu $a0, $sp, 0x54
    addiu $s0, $sp, 0x54
    addiu $s3, $sp, 0x58
    li $s2, 0x20
8:
    lbu $t9, 0x0($s0)
    nop
    beq $s2, $t9, 9f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t1, $a3, 0xFFFF
    sra $t0, $a0, 16
    move $a0, $t0
    move $a3, $t1
    li $a1, -0x58
    jal SpriteDraw
     move $a2, $v0
9:
    addiu $s0, $s0, 0x1
    bne $s0, $s3, 8b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x27
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x28
    lui $t2, %hi(time_up)
    lbu $t2, %lo(time_up)($t2)
    nop
    beq $t2, $zero, 10f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, 0x40
    li $a1, 0x54
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4F
10:
    lui $a2, %hi(riders+0x2C3)
    lb $a2, %lo(riders+0x2C3)($a2)
    addiu $a0, $sp, 0x54
    slti $at, $a2, 0xA
    bne $at, $zero, 11f
     lui $a1, %hi(D_800E172C)
    jal sprintf
     addiu $a1, $a1, %lo(D_800E172C)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x54($sp)
    li $a0, -0x64
    addiu $a3, $a3, -0x5
    andi $t3, $a3, 0xFFFF
    move $a3, $t3
    li $a1, -0x59
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x55($sp)
    li $a0, -0x5C
    addiu $a3, $a3, -0x5
    andi $t4, $a3, 0xFFFF
    move $a3, $t4
    li $a1, -0x59
    jal SpriteDraw
     move $a2, $v0
11:
    lw $ra, 0x34($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80078974 PanelTrickGameWords
# WHAT IT DOES: Writes the trick game's words.
# HOW: Two lines of text, on the list drawn after the pictures.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelTrickGameWords, "ax", @progbits
.globl PanelTrickGameWords
PanelTrickGameWords:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lui $a2, %hi(D_800E1730)
    addiu $a2, $a2, %lo(D_800E1730)
    li $a0, 0x60
    li $a1, -0x61
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a2, %hi(D_800E1738)
    addiu $a2, $a2, %lo(D_800E1738)
    li $a0, 0x38
    li $a1, 0x47
    jal SmallLettersWrite
     li $a3, 0x5
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800789C0 PanelShotGameDraw
# WHAT IT DOES: Draws the shot game's panel: the time left, the targets hit and
#   the shots left.
# HOW: As PanelTrickGameDraw; the shots stand as a row of pictures.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelShotGameDraw, "ax", @progbits
.globl PanelShotGameDraw
PanelShotGameDraw:
    addiu $sp, $sp, -0x60
    lui $v0, %hi(clock_down)
    addiu $v0, $v0, %lo(clock_down)
    lb $a2, 0x0($v0)
    sw $s4, 0x30($sp)
    sw $ra, 0x34($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $a0, 0x60($sp)
    bne $a2, $zero, 1f
     li $s4, 0xC
    lb $t6, 0x1($v0)
    lui $t7, %hi(frames_built)
    slti $at, $t6, 0xA
    beq $at, $zero, 1f
     nop
    lh $t7, %lo(frames_built)($t7)
    nop
    andi $t8, $t7, 0x1
    beq $t8, $zero, 1f
     nop
    li $s4, 0x10
1:
    lui $a1, %hi(D_800E1744)
    addiu $a1, $a1, %lo(D_800E1744)
    jal sprintf
     addiu $a0, $sp, 0x54
    andi $s3, $s4, 0xFFFF
    lui $s4, %hi(loaded_blocks)
    li $s1, 0x40
    addiu $s4, $s4, %lo(loaded_blocks)
    addiu $s0, $sp, 0x54
    addiu $s2, $sp, 0x56
2:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t0, $a3, 0xFFFF
    sra $t9, $a0, 16
    move $a0, $t9
    move $a3, $t0
    sw $s3, 0x10($sp)
    li $a1, 0x50
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 2b
     addiu $s1, $s1, 0x8
    lui $a2, %hi(clock_down+0x1)
    lb $a2, %lo(clock_down+0x1)($a2)
    lui $a1, %hi(D_800E174C)
    addiu $s1, $s1, 0x8
    addiu $a1, $a1, %lo(D_800E174C)
    jal sprintf
     addiu $a0, $sp, 0x54
    addiu $s0, $sp, 0x54
    addiu $s2, $sp, 0x56
3:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t2, $a3, 0xFFFF
    sra $t1, $a0, 16
    move $a0, $t1
    move $a3, $t2
    sw $s3, 0x10($sp)
    li $a1, 0x50
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 3b
     addiu $s1, $s1, 0x8
    lui $a2, %hi(clock_down+0x2)
    lh $a2, %lo(clock_down+0x2)($a2)
    lui $a1, %hi(D_800E1754)
    sra $t3, $a2, 8
    addiu $s1, $s1, 0x8
    move $a2, $t3
    addiu $a1, $a1, %lo(D_800E1754)
    jal sprintf
     addiu $a0, $sp, 0x54
    addiu $s0, $sp, 0x54
    addiu $s2, $sp, 0x56
4:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t5, $a3, 0xFFFF
    sra $t4, $a0, 16
    move $a0, $t4
    move $a3, $t5
    sw $s3, 0x10($sp)
    li $a1, 0x50
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 4b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, 0x50
    li $a1, 0x50
    move $a2, $v0
    li $a3, 0x36
    jal SpriteDrawRecoloured
     sw $s3, 0x10($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, 0x68
    li $a1, 0x50
    move $a2, $v0
    li $a3, 0x35
    jal SpriteDrawRecoloured
     sw $s3, 0x10($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, 0x68
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x20
    lui $a2, %hi(first_rider_targets_hit)
    lh $a2, %lo(first_rider_targets_hit)($a2)
    lui $a1, %hi(D_800E175C)
    addiu $a1, $a1, %lo(D_800E175C)
    jal sprintf
     addiu $a0, $sp, 0x54
    move $s1, $zero
    addiu $s0, $sp, 0x54
    addiu $s3, $sp, 0x56
    li $s2, 0x20
5:
    lbu $t6, 0x0($s0)
    nop
    beq $s2, $t6, 6f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    addiu $a0, $s1, 0x60
    addiu $a3, $a3, -0x5
    andi $t9, $a3, 0xFFFF
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    move $a3, $t9
    li $a1, -0x50
    jal SpriteDraw
     move $a2, $v0
6:
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s3
    bne $at, $zero, 5b
     addiu $s1, $s1, 0x8
    lui $t0, %hi(riders+0x510)
    lh $t0, %lo(riders+0x510)($t0)
    move $s1, $zero
    blez $t0, 8f
     move $s2, $zero
7:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    addiu $a0, $s1, -0x88
    sll $t1, $a0, 16
    sra $a0, $t1, 16
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x21
    lui $t3, %hi(riders+0x510)
    lh $t3, %lo(riders+0x510)($t3)
    addiu $s2, $s2, 0x1
    slt $at, $s2, $t3
    bne $at, $zero, 7b
     addiu $s1, $s1, 0x8
8:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x22
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x23
    lui $t4, %hi(time_up)
    lbu $t4, %lo(time_up)($t4)
    nop
    beq $t4, $zero, 9f
     lw $ra, 0x34($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, 0x40
    li $a1, 0x54
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4F
    lw $ra, 0x34($sp)
9:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80078D3C PanelShotGameWords
# WHAT IT DOES: Writes the shot game's words and how many targets there are.
# HOW: Two lines of text, on the list drawn after the pictures.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelShotGameWords, "ax", @progbits
.globl PanelShotGameWords
PanelShotGameWords:
    addiu $sp, $sp, -0x38
    sw $ra, 0x14($sp)
    sw $a0, 0x38($sp)
    lui $a2, %hi(D_800E1760)
    addiu $a2, $a2, %lo(D_800E1760)
    li $a0, 0x38
    li $a1, 0x47
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a2, %hi(target_count)
    lh $a2, %lo(target_count)($a2)
    lui $a1, %hi(D_800E176C)
    addiu $a1, $a1, %lo(D_800E176C)
    jal sprintf
     addiu $a0, $sp, 0x18
    li $a0, 0x70
    li $a1, -0x48
    addiu $a2, $sp, 0x18
    jal SmallLettersWrite
     li $a3, 0x6
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @routine 80078D9C PanelSpeedGameDraw
# WHAT IT DOES: Draws the speed game's panel: the clock, the first item's
#   picture and the coins taken.
# HOW: As PanelTrickGameDraw, with the clock that runs up and no blinking.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelSpeedGameDraw, "ax", @progbits
.globl PanelSpeedGameDraw
PanelSpeedGameDraw:
    addiu $sp, $sp, -0x48
    lui $a2, %hi(clock_up)
    sw $ra, 0x24($sp)
    sw $a0, 0x48($sp)
    lb $a2, %lo(clock_up)($a2)
    lui $a1, %hi(D_800E1770)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    addiu $a1, $a1, %lo(D_800E1770)
    jal sprintf
     addiu $a0, $sp, 0x3C
    lui $s2, %hi(loaded_blocks)
    li $s1, 0x48
    addiu $s2, $s2, %lo(loaded_blocks)
    addiu $s0, $sp, 0x3C
1:
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t7, $a3, 0xFFFF
    sra $t6, $a0, 16
    move $a0, $t6
    move $a3, $t7
    li $a1, 0x50
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    addiu $t8, $sp, 0x3E
    sltu $at, $s0, $t8
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x8
    lui $a2, %hi(clock_up+0x1)
    lb $a2, %lo(clock_up+0x1)($a2)
    lui $a1, %hi(D_800E1778)
    addiu $s1, $s1, 0x8
    addiu $a1, $a1, %lo(D_800E1778)
    jal sprintf
     addiu $a0, $sp, 0x3C
    addiu $s0, $sp, 0x3C
2:
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t0, $a3, 0xFFFF
    sra $t9, $a0, 16
    move $a0, $t9
    move $a3, $t0
    li $a1, 0x50
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    addiu $t1, $sp, 0x3E
    sltu $at, $s0, $t1
    bne $at, $zero, 2b
     addiu $s1, $s1, 0x8
    lui $a2, %hi(clock_up+0x2)
    lh $a2, %lo(clock_up+0x2)($a2)
    lui $a1, %hi(D_800E1780)
    sra $t2, $a2, 8
    addiu $s1, $s1, 0x8
    move $a2, $t2
    addiu $a1, $a1, %lo(D_800E1780)
    jal sprintf
     addiu $a0, $sp, 0x3C
    addiu $s0, $sp, 0x3C
3:
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t4, $a3, 0xFFFF
    sra $t3, $a0, 16
    move $a0, $t3
    move $a3, $t4
    li $a1, 0x50
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    addiu $t5, $sp, 0x3E
    bne $s0, $t5, 3b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    li $a0, 0x58
    li $a1, 0x50
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x36
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    li $a0, 0x70
    li $a1, 0x50
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x35
    lui $t6, %hi(time_up)
    lbu $t6, %lo(time_up)($t6)
    nop
    beq $t6, $zero, 4f
     nop
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    li $a0, 0x48
    li $a1, 0x54
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4F
4:
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    lui $a3, %hi(item_pictures+0x1)
    lbu $a3, %lo(item_pictures+0x1)($a3)
    li $a0, -0x88
    li $a1, -0x60
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x24
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x25
    lui $a2, %hi(riders+0x570)
    lh $a2, %lo(riders+0x570)($a2)
    lui $a1, %hi(D_800E1788)
    addiu $a1, $a1, %lo(D_800E1788)
    jal sprintf
     addiu $a0, $sp, 0x3C
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    lbu $a3, 0x3C($sp)
    li $a0, -0x60
    addiu $a3, $a3, -0x5
    andi $t7, $a3, 0xFFFF
    move $a3, $t7
    li $a1, -0x50
    jal SpriteDraw
     move $a2, $v0
    lbu $t8, 0x3D($sp)
    nop
    beq $t8, $zero, 5f
     lw $ra, 0x24($sp)
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    lbu $a3, 0x3D($sp)
    li $a0, -0x58
    addiu $a3, $a3, -0x5
    andi $t9, $a3, 0xFFFF
    move $a3, $t9
    li $a1, -0x50
    jal SpriteDraw
     move $a2, $v0
    lw $ra, 0x24($sp)
5:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80079068 PanelSpeedGameWords
# WHAT IT DOES: Writes the speed game's words, the target time and how many
#   coins there are.
# HOW: The count taken is printed too, then blanked: PanelSpeedGameDraw draws it in
#   larger digits at the same place.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelSpeedGameWords, "ax", @progbits
.globl PanelSpeedGameWords
PanelSpeedGameWords:
    addiu $sp, $sp, -0x48
    sw $ra, 0x1C($sp)
    sw $a0, 0x48($sp)
    lui $a2, %hi(D_800E178C)
    addiu $a2, $a2, %lo(D_800E178C)
    li $a0, 0x48
    li $a1, 0x47
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a2, %hi(D_800E1798)
    addiu $a2, $a2, %lo(D_800E1798)
    li $a0, 0x32
    li $a1, -0x60
    jal SmallLettersWrite
     li $a3, 0x7
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $t8, %hi(speed_game_targets)
    addiu $t8, $t8, %lo(speed_game_targets)
    sll $t7, $t6, 2
    addu $v0, $t7, $t8
    lh $t9, 0x2($v0)
    lb $a2, 0x0($v0)
    lb $a3, 0x1($v0)
    lui $a1, %hi(D_800E17A4)
    sra $t0, $t9, 8
    sw $t0, 0x10($sp)
    addiu $a1, $a1, %lo(D_800E17A4)
    jal sprintf
     addiu $a0, $sp, 0x28
    li $a0, 0x48
    li $a1, -0x57
    addiu $a2, $sp, 0x28
    jal SmallLettersWrite
     li $a3, 0x7
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    lh $a2, 0x570($v0)
    lh $a3, 0x572($v0)
    lui $a1, %hi(D_800E17B8)
    addiu $a1, $a1, %lo(D_800E17B8)
    jal sprintf
     addiu $a0, $sp, 0x28
    lbu $t2, 0x2A($sp)
    li $t1, 0x20
    li $at, 0x2F
    beq $t2, $at, 1f
     sb $t1, 0x29($sp)
    li $t3, 0x20
    sb $t3, 0x2A($sp)
1:
    li $a0, -0x68
    li $a1, -0x48
    addiu $a2, $sp, 0x28
    jal SmallLettersWrite
     li $a3, 0x6
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 80079154 PanelTimeAttackDraw
# WHAT IT DOES: Draws the time attack's panel: the lap's clock and the item
#   held.
# HOW: As PanelSpeedGameDraw.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelTimeAttackDraw, "ax", @progbits
.globl PanelTimeAttackDraw
PanelTimeAttackDraw:
    addiu $sp, $sp, -0x48
    lui $a2, %hi(clock_up)
    sw $ra, 0x24($sp)
    sw $a0, 0x48($sp)
    lb $a2, %lo(clock_up)($a2)
    lui $a1, %hi(D_800E17C0)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    addiu $a1, $a1, %lo(D_800E17C0)
    jal sprintf
     addiu $a0, $sp, 0x3C
    lui $s3, %hi(loaded_blocks)
    li $s1, 0x48
    addiu $s3, $s3, %lo(loaded_blocks)
    addiu $s0, $sp, 0x3C
    addiu $s2, $sp, 0x3E
1:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t7, $a3, 0xFFFF
    sra $t6, $a0, 16
    move $a0, $t6
    move $a3, $t7
    li $a1, 0x50
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x8
    lui $a2, %hi(clock_up+0x1)
    lb $a2, %lo(clock_up+0x1)($a2)
    lui $a1, %hi(D_800E17C8)
    addiu $s1, $s1, 0x8
    addiu $a1, $a1, %lo(D_800E17C8)
    jal sprintf
     addiu $a0, $sp, 0x3C
    addiu $s0, $sp, 0x3C
    addiu $s2, $sp, 0x3E
2:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t9, $a3, 0xFFFF
    sra $t8, $a0, 16
    move $a0, $t8
    move $a3, $t9
    li $a1, 0x50
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 2b
     addiu $s1, $s1, 0x8
    lui $a2, %hi(clock_up+0x2)
    lh $a2, %lo(clock_up+0x2)($a2)
    lui $a1, %hi(D_800E17D0)
    sra $t0, $a2, 8
    addiu $s1, $s1, 0x8
    move $a2, $t0
    addiu $a1, $a1, %lo(D_800E17D0)
    jal sprintf
     addiu $a0, $sp, 0x3C
    addiu $s0, $sp, 0x3C
    addiu $s2, $sp, 0x3E
3:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t2, $a3, 0xFFFF
    sra $t1, $a0, 16
    move $a0, $t1
    move $a3, $t2
    li $a1, 0x50
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    bne $s0, $s2, 3b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    li $a0, 0x58
    li $a1, 0x50
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x36
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    li $a0, 0x70
    li $a1, 0x50
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x35
    lui $s0, %hi(riders)
    addiu $s0, $s0, %lo(riders)
    lb $t3, 0x515($s0)
    nop
    beq $t3, $zero, 4f
     nop
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lb $t4, 0x515($s0)
    lui $a3, %hi(item_pictures)
    addu $a3, $a3, $t4
    lbu $a3, %lo(item_pictures)($a3)
    li $a0, -0x10
    li $a1, -0x60
    jal SpriteDraw
     move $a2, $v0
4:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x24
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x2A
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 80079394 PanelTimeAttackWords
# WHAT IT DOES: Writes the time attack's words and the course's best lap.
# HOW: The best lap comes from the save data.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelTimeAttackWords, "ax", @progbits
.globl PanelTimeAttackWords
PanelTimeAttackWords:
    addiu $sp, $sp, -0x48
    sw $ra, 0x1C($sp)
    sw $a0, 0x48($sp)
    lui $a2, %hi(D_800E17D8)
    addiu $a2, $a2, %lo(D_800E17D8)
    li $a0, 0x48
    li $a1, 0x47
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a2, %hi(D_800E17E4)
    addiu $a2, $a2, %lo(D_800E17E4)
    li $a0, 0x48
    li $a1, -0x61
    jal SmallLettersWrite
     li $a3, 0x7
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $t8, %hi(save_records)
    sll $t7, $t6, 2
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(save_records)
    addu $v0, $t7, $t8
    lh $t9, 0x50($v0)
    lb $a2, 0x4E($v0)
    lb $a3, 0x4F($v0)
    lui $a1, %hi(D_800E17F0)
    sra $t0, $t9, 8
    sw $t0, 0x10($sp)
    addiu $a1, $a1, %lo(D_800E17F0)
    jal sprintf
     addiu $a0, $sp, 0x28
    li $a0, 0x48
    li $a1, -0x58
    addiu $a2, $sp, 0x28
    jal SmallLettersWrite
     li $a3, 0x7
    lw $ra, 0x1C($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 80079438 PanelOneDraw
# WHAT IT DOES: Draws the panel of a race with one player: coins, shot, item,
#   place and lap.
# HOW: The coins change palette below 100. A shot or an item just taken is drawn
#   at the scale of its count while that runs down.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelOneDraw, "ax", @progbits
.globl PanelOneDraw
PanelOneDraw:
    addiu $sp, $sp, -0x78
    sw $s7, 0x38($sp)
    lui $s7, %hi(riders)
    addiu $s7, $s7, %lo(riders)
    sw $ra, 0x3C($sp)
    sw $a0, 0x78($sp)
    lw $a2, 0x568($s7)
    lui $a1, %hi(D_800E1804)
    sw $s6, 0x34($sp)
    sw $s5, 0x30($sp)
    sw $s4, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    addiu $a1, $a1, %lo(D_800E1804)
    jal sprintf
     addiu $a0, $sp, 0x4C
    lw $t6, 0x568($s7)
    li $s1, 0x50
    slti $at, $t6, 0x64
    beq $at, $zero, 1f
     addiu $s0, $sp, 0x4C
    b 2f
     li $s5, 0x10
1:
    li $s5, 0xE
2:
    lui $s6, %hi(loaded_blocks)
    addiu $s6, $s6, %lo(loaded_blocks)
    addiu $s4, $sp, 0x51
    li $s3, 0x20
3:
    lbu $t7, 0x0($s0)
    nop
    beq $s3, $t7, 4f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     andi $s2, $s5, 0xFFFF
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t9, $a3, 0xFFFF
    sra $t8, $a0, 16
    move $a0, $t8
    move $a3, $t9
    sw $s2, 0x10($sp)
    li $a1, 0x50
    jal SpriteDrawRecoloured
     move $a2, $v0
4:
    addiu $s0, $s0, 0x1
    bne $s0, $s4, 3b
     addiu $s1, $s1, 0x8
    lh $a0, 0x38($s6)
    jal MemoryAddress
     nop
    lui $a3, %hi(coin_frame)
    lh $a3, %lo(coin_frame)($a3)
    li $a0, 0x78
    sra $t0, $a3, 1
    addiu $a3, $t0, 0x4
    andi $t1, $a3, 0xFFFF
    move $a3, $t1
    li $a1, 0x50
    jal SpriteDraw
     move $a2, $v0
    lb $t2, 0x513($s7)
    nop
    beq $t2, $zero, 5f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $t4, 0x512($s7)
    lui $t5, %hi(shot_pictures)
    addu $t5, $t5, $t4
    lbu $t5, %lo(shot_pictures)($t5)
    lb $t3, 0x514($s7)
    lb $t7, 0x513($s7)
    addu $a3, $t3, $t5
    addiu $a3, $a3, -0x1
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    li $a0, -0x20
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDrawShrunk
     sw $t7, 0x10($sp)
    b 6f
     lb $t2, 0x516($s7)
5:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $t9, 0x512($s7)
    lui $t0, %hi(shot_pictures)
    addu $t0, $t0, $t9
    lbu $t0, %lo(shot_pictures)($t0)
    lb $t8, 0x514($s7)
    li $a0, -0x20
    addu $a3, $t8, $t0
    addiu $a3, $a3, -0x1
    andi $t1, $a3, 0xFFFF
    move $a3, $t1
    li $a1, -0x60
    jal SpriteDraw
     move $a2, $v0
    lb $t2, 0x516($s7)
6:
    nop
    beq $t2, $zero, 7f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $t4, 0x515($s7)
    lui $a3, %hi(item_pictures)
    lb $t3, 0x516($s7)
    addu $a3, $a3, $t4
    lbu $a3, %lo(item_pictures)($a3)
    move $a0, $zero
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDrawShrunk
     sw $t3, 0x10($sp)
    b 8f
     lh $a0, 0x3E($s6)
7:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $t5, 0x515($s7)
    lui $a3, %hi(item_pictures)
    addu $a3, $a3, $t5
    lbu $a3, %lo(item_pictures)($a3)
    move $a0, $zero
    li $a1, -0x60
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s6)
8:
    jal MemoryAddress
     nop
    lb $a3, 0x509($s7)
    li $a0, -0x88
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    li $a1, 0x40
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x39
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $a3, 0x508($s7)
    li $t9, 0xE
    addiu $a3, $a3, 0x2C
    andi $t7, $a3, 0xFFFF
    move $a3, $t7
    sw $t9, 0x10($sp)
    li $a0, -0x68
    li $a1, -0x60
    jal SpriteDrawRecoloured
     move $a2, $v0
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    li $a0, -0x5C
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x38
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lui $a3, %hi(lap_count)
    lh $a3, %lo(lap_count)($a3)
    li $t0, 0xE
    addiu $a3, $a3, 0x2B
    andi $t8, $a3, 0xFFFF
    move $a3, $t8
    sw $t0, 0x10($sp)
    li $a0, -0x50
    li $a1, -0x60
    jal SpriteDrawRecoloured
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    lw $s4, 0x2C($sp)
    lw $s5, 0x30($sp)
    lw $s6, 0x34($sp)
    lw $s7, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 80079750 PanelOneWords
# WHAT IT DOES: Nothing: a race with one player has no words on its panel.
# HOW: Returns.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelOneWords, "ax", @progbits
.globl PanelOneWords
PanelOneWords:
    jr $ra
     sw $a0, 0x0($sp)

# @routine 80079758 PanelShortDraw
# WHAT IT DOES: Draws the short panel: coins, shot and item.
# HOW: As PanelOneDraw without the place and the laps.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelShortDraw, "ax", @progbits
.globl PanelShortDraw
PanelShortDraw:
    addiu $sp, $sp, -0x78
    sw $s7, 0x38($sp)
    lui $s7, %hi(riders)
    addiu $s7, $s7, %lo(riders)
    sw $ra, 0x3C($sp)
    sw $a0, 0x78($sp)
    lw $a2, 0x568($s7)
    lui $a1, %hi(D_800E180C)
    sw $s6, 0x34($sp)
    sw $s5, 0x30($sp)
    sw $s4, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    addiu $a1, $a1, %lo(D_800E180C)
    jal sprintf
     addiu $a0, $sp, 0x4C
    lw $t6, 0x568($s7)
    li $s1, 0x50
    slti $at, $t6, 0x64
    beq $at, $zero, 1f
     addiu $s0, $sp, 0x4C
    b 2f
     li $s5, 0x10
1:
    li $s5, 0xE
2:
    lui $s6, %hi(loaded_blocks)
    addiu $s6, $s6, %lo(loaded_blocks)
    addiu $s4, $sp, 0x51
    li $s3, 0x20
3:
    lbu $t7, 0x0($s0)
    nop
    beq $s3, $t7, 4f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     andi $s2, $s5, 0xFFFF
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t9, $a3, 0xFFFF
    sra $t8, $a0, 16
    move $a0, $t8
    move $a3, $t9
    sw $s2, 0x10($sp)
    li $a1, 0x50
    jal SpriteDrawRecoloured
     move $a2, $v0
4:
    addiu $s0, $s0, 0x1
    bne $s0, $s4, 3b
     addiu $s1, $s1, 0x8
    lh $a0, 0x38($s6)
    jal MemoryAddress
     nop
    lui $a3, %hi(coin_frame)
    lh $a3, %lo(coin_frame)($a3)
    li $a0, 0x78
    sra $t0, $a3, 1
    addiu $a3, $t0, 0x4
    andi $t1, $a3, 0xFFFF
    move $a3, $t1
    li $a1, 0x50
    jal SpriteDraw
     move $a2, $v0
    lb $t2, 0x513($s7)
    nop
    beq $t2, $zero, 5f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $t4, 0x512($s7)
    lui $t5, %hi(shot_pictures)
    addu $t5, $t5, $t4
    lbu $t5, %lo(shot_pictures)($t5)
    lb $t3, 0x514($s7)
    lb $t7, 0x513($s7)
    addu $a3, $t3, $t5
    addiu $a3, $a3, -0x1
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    li $a0, -0x20
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDrawShrunk
     sw $t7, 0x10($sp)
    b 6f
     lb $t2, 0x516($s7)
5:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $t9, 0x512($s7)
    lui $t0, %hi(shot_pictures)
    addu $t0, $t0, $t9
    lbu $t0, %lo(shot_pictures)($t0)
    lb $t8, 0x514($s7)
    li $a0, -0x20
    addu $a3, $t8, $t0
    addiu $a3, $a3, -0x1
    andi $t1, $a3, 0xFFFF
    move $a3, $t1
    li $a1, -0x60
    jal SpriteDraw
     move $a2, $v0
    lb $t2, 0x516($s7)
6:
    nop
    beq $t2, $zero, 7f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $t4, 0x515($s7)
    lui $a3, %hi(item_pictures)
    lb $t3, 0x516($s7)
    addu $a3, $a3, $t4
    lbu $a3, %lo(item_pictures)($a3)
    move $a0, $zero
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDrawShrunk
     sw $t3, 0x10($sp)
    b 8f
     lh $a0, 0x3E($s6)
7:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lb $t5, 0x515($s7)
    lui $a3, %hi(item_pictures)
    addu $a3, $a3, $t5
    lbu $a3, %lo(item_pictures)($a3)
    move $a0, $zero
    li $a1, -0x60
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s6)
8:
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x24
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, 0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x29
    lw $ra, 0x3C($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    lw $s4, 0x2C($sp)
    lw $s5, 0x30($sp)
    lw $s6, 0x34($sp)
    lw $s7, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 800799DC PanelHalfDraw
# WHAT IT DOES: Draws one half of the panel of a race with two players: coins,
#   shot, item and place.
# HOW: As PanelOneDraw for the rider whose half is drawn. The coins and the lap
#   stand at the outer edge of each half.
# Entry: its word, unused; view_number the half. Exit: nothing.
.section .text.PanelHalfDraw, "ax", @progbits
.globl PanelHalfDraw
PanelHalfDraw:
    addiu $sp, $sp, -0x80
    lui $v0, %hi(view_number)
    lbu $v0, %lo(view_number)($v0)
    sw $ra, 0x3C($sp)
    sw $s7, 0x38($sp)
    sw $s6, 0x34($sp)
    sw $s5, 0x30($sp)
    sw $s4, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    bne $v0, $zero, 1f
     sw $a0, 0x80($sp)
    b 2f
     li $s2, -0x28
1:
    li $s2, 0x1A
2:
    sll $t6, $v0, 2
    subu $t6, $t6, $v0
    sll $t6, $t6, 5
    addu $t6, $t6, $v0
    sll $t6, $t6, 2
    subu $t6, $t6, $v0
    sll $t6, $t6, 2
    lui $a2, %hi(riders+0x568)
    addu $a2, $a2, $t6
    lw $a2, %lo(riders+0x568)($a2)
    lui $a1, %hi(D_800E1814)
    addiu $a1, $a1, %lo(D_800E1814)
    jal sprintf
     addiu $a0, $sp, 0x50
    lui $t7, %hi(view_number)
    lbu $t7, %lo(view_number)($t7)
    lui $t9, %hi(riders+0x568)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $t9, $t9, $t8
    lw $t9, %lo(riders+0x568)($t9)
    li $s1, 0x50
    slti $at, $t9, 0x64
    beq $at, $zero, 3f
     addiu $s0, $sp, 0x50
    b 4f
     li $s5, 0x10
3:
    li $s5, 0xE
4:
    sll $s6, $s2, 16
    sra $t0, $s6, 16
    lui $s7, %hi(loaded_blocks)
    addiu $s7, $s7, %lo(loaded_blocks)
    move $s6, $t0
    addiu $s4, $sp, 0x55
    li $s3, 0x20
5:
    lbu $t1, 0x0($s0)
    nop
    beq $s3, $t1, 6f
     nop
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     andi $s2, $s5, 0xFFFF
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s6, 16
    addiu $a3, $a3, -0x5
    andi $t4, $a3, 0xFFFF
    sra $t3, $a1, 16
    sra $t2, $a0, 16
    move $a0, $t2
    move $a1, $t3
    move $a3, $t4
    sw $s2, 0x10($sp)
    jal SpriteDrawRecoloured
     move $a2, $v0
6:
    addiu $s0, $s0, 0x1
    bne $s0, $s4, 5b
     addiu $s1, $s1, 0x8
    lh $a0, 0x38($s7)
    jal MemoryAddress
     nop
    lui $a3, %hi(coin_frame)
    lh $a3, %lo(coin_frame)($a3)
    sll $a1, $s6, 16
    sra $t6, $a3, 1
    addiu $a3, $t6, 0x4
    andi $t7, $a3, 0xFFFF
    sra $t5, $a1, 16
    move $a1, $t5
    move $a3, $t7
    li $a0, 0x78
    jal SpriteDraw
     move $a2, $v0
    lui $t8, %hi(view_number)
    lbu $t8, %lo(view_number)($t8)
    lui $t0, %hi(riders+0x513)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t0, $t0, $t9
    lb $t0, %lo(riders+0x513)($t0)
    nop
    beq $t0, $zero, 7f
     nop
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     nop
    lui $t1, %hi(view_number)
    lbu $t1, %lo(view_number)($t1)
    lui $t3, %hi(riders)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addiu $t3, $t3, %lo(riders)
    addu $v1, $t2, $t3
    lb $t5, 0x512($v1)
    lui $t6, %hi(shot_pictures)
    addu $t6, $t6, $t5
    lbu $t6, %lo(shot_pictures)($t6)
    lb $t4, 0x514($v1)
    lb $t8, 0x513($v1)
    addu $a3, $t4, $t6
    addiu $a3, $a3, -0x1
    andi $t7, $a3, 0xFFFF
    move $a3, $t7
    li $a0, -0x88
    li $a1, -0x30
    move $a2, $v0
    jal SpriteDrawShrunk
     sw $t8, 0x10($sp)
    b 8f
     nop
7:
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     nop
    lui $t9, %hi(view_number)
    lbu $t9, %lo(view_number)($t9)
    lui $t1, %hi(riders)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    addu $t0, $t0, $t9
    sll $t0, $t0, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    addiu $t1, $t1, %lo(riders)
    addu $v1, $t0, $t1
    lb $t3, 0x512($v1)
    lui $t5, %hi(shot_pictures)
    addu $t5, $t5, $t3
    lbu $t5, %lo(shot_pictures)($t5)
    lb $t2, 0x514($v1)
    li $a0, -0x88
    addu $a3, $t2, $t5
    addiu $a3, $a3, -0x1
    andi $t4, $a3, 0xFFFF
    move $a3, $t4
    li $a1, -0x30
    jal SpriteDraw
     move $a2, $v0
8:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    lui $t8, %hi(riders+0x516)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addu $t8, $t8, $t7
    lb $t8, %lo(riders+0x516)($t8)
    nop
    beq $t8, $zero, 9f
     nop
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     nop
    lui $t9, %hi(view_number)
    lbu $t9, %lo(view_number)($t9)
    lui $t1, %hi(riders)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    addu $t0, $t0, $t9
    sll $t0, $t0, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    addiu $t1, $t1, %lo(riders)
    addu $v1, $t0, $t1
    lb $t3, 0x515($v1)
    lui $a3, %hi(item_pictures)
    lb $t2, 0x516($v1)
    addu $a3, $a3, $t3
    lbu $a3, %lo(item_pictures)($a3)
    li $a0, -0x68
    li $a1, -0x30
    move $a2, $v0
    jal SpriteDrawShrunk
     sw $t2, 0x10($sp)
    b 10f
     lh $a0, 0x3E($s7)
9:
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     nop
    lui $t5, %hi(view_number)
    lbu $t5, %lo(view_number)($t5)
    lui $t6, %hi(riders+0x515)
    sll $t4, $t5, 2
    subu $t4, $t4, $t5
    sll $t4, $t4, 5
    addu $t4, $t4, $t5
    sll $t4, $t4, 2
    subu $t4, $t4, $t5
    sll $t4, $t4, 2
    addu $t6, $t6, $t4
    lb $t6, %lo(riders+0x515)($t6)
    lui $a3, %hi(item_pictures)
    addu $a3, $a3, $t6
    lbu $a3, %lo(item_pictures)($a3)
    li $a0, -0x68
    li $a1, -0x30
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s7)
10:
    jal MemoryAddress
     nop
    lui $t7, %hi(view_number)
    lbu $t7, %lo(view_number)($t7)
    lui $a3, %hi(riders+0x509)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $a3, $a3, $t8
    lb $a3, %lo(riders+0x509)($a3)
    li $a0, -0x88
    andi $t9, $a3, 0xFFFF
    move $a3, $t9
    li $a1, 0x12
    jal SpriteDraw
     move $a2, $v0
    lui $t0, %hi(view_number)
    lbu $t0, %lo(view_number)($t0)
    li $s2, 0x2A
    bne $t0, $zero, 11f
     nop
    b 11f
     li $s2, -0x30
11:
    lh $a0, 0x3E($s7)
    jal MemoryAddress
     nop
    sll $a1, $s2, 16
    sra $t1, $a1, 16
    move $a1, $t1
    li $a0, 0x58
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x1A
    lw $ra, 0x3C($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    lw $s4, 0x2C($sp)
    lw $s5, 0x30($sp)
    lw $s6, 0x34($sp)
    lw $s7, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80079E48 PanelHalfWords
# WHAT IT DOES: Writes the lap on one half of the panel of a race with two
#   players.
# HOW: Three letters: the lap, a stroke, how many there are.
# Entry: its word, unused; view_number the half. Exit: nothing.
.section .text.PanelHalfWords, "ax", @progbits
.globl PanelHalfWords
PanelHalfWords:
    lui $v0, %hi(view_number)
    lbu $v0, %lo(view_number)($v0)
    addiu $sp, $sp, -0x28
    sw $ra, 0x14($sp)
    bne $v0, $zero, 1f
     sw $a0, 0x28($sp)
    b 2f
     li $v1, -0x30
1:
    li $v1, 0x2A
2:
    sll $t7, $v0, 2
    subu $t7, $t7, $v0
    sll $t7, $t7, 5
    addu $t7, $t7, $v0
    sll $t7, $t7, 2
    subu $t7, $t7, $v0
    sll $t7, $t7, 2
    lui $a2, %hi(riders+0x508)
    addu $a2, $a2, $t7
    lb $a2, %lo(riders+0x508)($a2)
    sll $a1, $v1, 16
    addiu $a2, $a2, 0x31
    andi $t8, $a2, 0xFF
    sra $t6, $a1, 16
    move $a1, $t6
    sw $t6, 0x1C($sp)
    move $a2, $t8
    li $a0, 0x70
    jal SmallLetterDraw
     li $a3, 0x2
    lh $a1, 0x1E($sp)
    li $a0, 0x78
    li $a2, 0x2F
    jal SmallLetterDraw
     li $a3, 0x2
    lui $a2, %hi(lap_count)
    lh $a2, %lo(lap_count)($a2)
    lh $a1, 0x1E($sp)
    addiu $a2, $a2, 0x30
    andi $t9, $a2, 0xFF
    move $a2, $t9
    li $a0, 0x80
    jal SmallLetterDraw
     li $a3, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80079F04 PanelQuarterDraw
# WHAT IT DOES: Draws one quarter of the panel of a race with three or four
#   players.
# HOW: Everything goes through the scaled draw, at one more than the count that
#   runs down. The last picture stands on the outer side.
# Entry: its word, unused; view_number the quarter. Exit: nothing.
.section .text.PanelQuarterDraw, "ax", @progbits
.globl PanelQuarterDraw
PanelQuarterDraw:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    lui $s0, %hi(loaded_blocks)
    addiu $s0, $s0, %lo(loaded_blocks)
    sw $a0, 0x28($sp)
    sw $ra, 0x24($sp)
    lh $a0, 0x38($s0)
    jal MemoryAddress
     nop
    lui $a3, %hi(coin_frame)
    lh $a3, %lo(coin_frame)($a3)
    li $t8, 0x1
    sra $t6, $a3, 1
    addiu $a3, $t6, 0x4
    andi $t7, $a3, 0xFFFF
    move $a3, $t7
    sw $t8, 0x10($sp)
    li $a0, 0x38
    li $a1, 0x24
    jal SpriteDrawShrunk
     move $a2, $v0
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    lui $t9, %hi(view_number)
    lbu $t9, %lo(view_number)($t9)
    lui $t1, %hi(riders)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    addu $t0, $t0, $t9
    sll $t0, $t0, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    addiu $t1, $t1, %lo(riders)
    addu $v1, $t0, $t1
    lb $t3, 0x512($v1)
    lui $t4, %hi(shot_pictures)
    addu $t4, $t4, $t3
    lbu $t4, %lo(shot_pictures)($t4)
    lb $t2, 0x514($v1)
    lb $t6, 0x513($v1)
    addu $a3, $t2, $t4
    addiu $a3, $a3, -0x1
    andi $t5, $a3, 0xFFFF
    addiu $t7, $t6, 0x1
    sw $t7, 0x10($sp)
    move $a3, $t5
    li $a0, -0x18
    li $a1, -0x38
    jal SpriteDrawShrunk
     move $a2, $v0
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    lui $t8, %hi(view_number)
    lbu $t8, %lo(view_number)($t8)
    lui $t0, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t0, $t0, %lo(riders)
    addu $v1, $t9, $t0
    lb $t1, 0x515($v1)
    lb $t3, 0x516($v1)
    lui $a3, %hi(item_pictures)
    addu $a3, $a3, $t1
    lbu $a3, %lo(item_pictures)($a3)
    addiu $t2, $t3, 0x1
    sw $t2, 0x10($sp)
    li $a0, -0x8
    li $a1, -0x38
    jal SpriteDrawShrunk
     move $a2, $v0
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    lui $t4, %hi(view_number)
    lbu $t4, %lo(view_number)($t4)
    lui $a3, %hi(riders+0x509)
    sll $t5, $t4, 2
    subu $t5, $t5, $t4
    sll $t5, $t5, 5
    addu $t5, $t5, $t4
    sll $t5, $t5, 2
    subu $t5, $t5, $t4
    sll $t5, $t5, 2
    addu $a3, $a3, $t5
    lb $a3, %lo(riders+0x509)($a3)
    li $t7, 0x1
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    sw $t7, 0x10($sp)
    li $a0, -0x4C
    li $a1, 0x18
    jal SpriteDrawShrunk
     move $a2, $v0
    lui $t8, %hi(view_number)
    lbu $t8, %lo(view_number)($t8)
    nop
    slti $at, $t8, 0x2
    beq $at, $zero, 1f
     nop
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, -0x44
    li $a1, -0x30
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x1A
    b 2f
     lw $ra, 0x24($sp)
1:
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, 0x14
    li $a1, -0x30
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x1A
    lw $ra, 0x24($sp)
2:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8007A108 PanelQuarterWords
# WHAT IT DOES: Writes the coins and the lap on one quarter of the panel of a
#   race with three or four players.
# HOW: The coins change colour below 100.
# Entry: its word, unused; view_number the quarter. Exit: nothing.
.section .text.PanelQuarterWords, "ax", @progbits
.globl PanelQuarterWords
PanelQuarterWords:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    addiu $sp, $sp, -0x48
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    lui $a2, %hi(riders+0x568)
    addu $a2, $a2, $t7
    sw $ra, 0x14($sp)
    sw $a0, 0x48($sp)
    lw $a2, %lo(riders+0x568)($a2)
    lui $a1, %hi(D_800E181C)
    addiu $a1, $a1, %lo(D_800E181C)
    jal sprintf
     addiu $a0, $sp, 0x20
    lui $t8, %hi(view_number)
    lbu $t8, %lo(view_number)($t8)
    lui $t0, %hi(riders+0x568)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t0, $t0, $t9
    lw $t0, %lo(riders+0x568)($t0)
    li $a0, 0x14
    slti $at, $t0, 0x64
    beq $at, $zero, 1f
     li $a1, 0x28
    b 2f
     li $v0, 0x1
1:
    li $v0, 0x2
2:
    addiu $a2, $sp, 0x20
    jal SmallLettersWrite
     andi $a3, $v0, 0xFFFF
    lui $v1, %hi(view_number)
    lbu $v1, %lo(view_number)($v1)
    li $a1, -0x30
    slti $at, $v1, 0x2
    beq $at, $zero, 3f
     sll $t2, $v1, 2
    b 4f
     li $v0, -0x2C
3:
    li $v0, 0x2C
4:
    subu $t2, $t2, $v1
    sll $t2, $t2, 5
    addu $t2, $t2, $v1
    sll $t2, $t2, 2
    subu $t2, $t2, $v1
    sll $t2, $t2, 2
    lui $a2, %hi(riders+0x508)
    addu $a2, $a2, $t2
    lb $a2, %lo(riders+0x508)($a2)
    sll $a0, $v0, 16
    addiu $a2, $a2, 0x31
    andi $t3, $a2, 0xFF
    sra $t1, $a0, 16
    move $a0, $t1
    move $a2, $t3
    li $a3, 0x2
    jal SmallLetterDraw
     sw $v0, 0x44($sp)
    lw $v0, 0x44($sp)
    li $a1, -0x30
    addiu $a0, $v0, 0x8
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    li $a2, 0x2F
    jal SmallLetterDraw
     li $a3, 0x2
    lui $a2, %hi(lap_count)
    lw $v0, 0x44($sp)
    lh $a2, %lo(lap_count)($a2)
    addiu $a0, $v0, 0x10
    addiu $a2, $a2, 0x30
    andi $t8, $a2, 0xFF
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    move $a2, $t8
    li $a1, -0x30
    jal SmallLetterDraw
     li $a3, 0x2
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x48
    jr $ra
     nop

# @routine 8007A278 PanelEmptyQuarterDraw
# WHAT IT DOES: Draws the picture that fills the fourth quarter when three play.
# HOW: One picture of the panel's sheet.
# Entry: its word, unused. Exit: nothing.
.section .text.PanelEmptyQuarterDraw, "ax", @progbits
.globl PanelEmptyQuarterDraw
PanelEmptyQuarterDraw:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    lui $a0, %hi(loaded_blocks+0x3E)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    li $a0, 0xC
    li $a1, 0x2C
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x90
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007A2B8 ClockUpStep
# WHAT IT DOES: Runs the clock that counts up by one frame.
# HOW: Carries by hand and stops at 99'59"99. A carry drops what the fraction
#   had left over.
# Entry: nothing. Exit: clock_up.
.section .text.ClockUpStep, "ax", @progbits
.globl ClockUpStep
ClockUpStep:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    lui $v0, %hi(clock_up)
    bne $t6, $zero, 1f
     addiu $v0, $v0, %lo(clock_up)
    lh $t7, 0x2($v0)
    nop
    addiu $t8, $t7, 0x358
    sh $t8, 0x2($v0)
    lh $t9, 0x2($v0)
    nop
    slti $at, $t9, 0x6401
    bne $at, $zero, 1f
     nop
    lb $t0, 0x1($v0)
    sh $zero, 0x2($v0)
    addiu $t1, $t0, 0x1
    sb $t1, 0x1($v0)
    lb $t2, 0x1($v0)
    nop
    slti $at, $t2, 0x3C
    bne $at, $zero, 1f
     nop
    lb $t3, 0x0($v0)
    sb $zero, 0x1($v0)
    addiu $t4, $t3, 0x1
    sb $t4, 0x0($v0)
    lb $t5, 0x0($v0)
    li $t6, 0x6300
    slti $at, $t5, 0x63
    bne $at, $zero, 1f
     li $t7, 0x3B
    li $t8, 0x63
    sh $t6, 0x2($v0)
    sb $t7, 0x1($v0)
    sb $t8, 0x0($v0)
1:
    jr $ra
     nop

# @routine 8007A350 ClockDownStep
# WHAT IT DOES: Runs the clock that counts down by one frame.
# HOW: Borrows by hand and stops at zero.
# Entry: nothing. Exit: clock_down.
.section .text.ClockDownStep, "ax", @progbits
.globl ClockDownStep
ClockDownStep:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    lui $v0, %hi(clock_down)
    bne $t6, $zero, 1f
     addiu $v0, $v0, %lo(clock_down)
    lh $t7, 0x2($v0)
    nop
    addiu $t8, $t7, -0x358
    sh $t8, 0x2($v0)
    lh $t9, 0x2($v0)
    nop
    bgez $t9, 1f
     nop
    lb $t1, 0x1($v0)
    li $t0, 0x60F8
    addiu $t2, $t1, -0x1
    sb $t2, 0x1($v0)
    lb $t3, 0x1($v0)
    sh $t0, 0x2($v0)
    bgez $t3, 1f
     nop
    lb $t5, 0x0($v0)
    li $t4, 0x3B
    addiu $t6, $t5, -0x1
    sb $t6, 0x0($v0)
    lb $t7, 0x0($v0)
    sb $t4, 0x1($v0)
    bgez $t7, 1f
     nop
    sh $zero, 0x2($v0)
    sb $zero, 0x1($v0)
    sb $zero, 0x0($v0)
1:
    jr $ra
     nop

# @routine 8007A3D8 ProgressMarkersDraw
# WHAT IT DOES: Draws the course's line and on it a marker for each rider, the
#   leader's last so that it lies on top.
# HOW: Sorts the riders by place, then draws from the last to the first. A rider
#   with bit 21 of flags set unfolds its marker over six pictures and keeps the
#   fifth; when the bit goes, the marker folds. It is drawn 8 to the left while
#   unfolded, and in its own palette while ghost_count runs. For any other panel than
#   the first four the place is never set.
# Entry: its word, unused. Exit: nothing.
.section .text.ProgressMarkersDraw, "ax", @progbits
.globl ProgressMarkersDraw
ProgressMarkersDraw:
    addiu $sp, $sp, -0x88
    sw $s1, 0x24($sp)
    sw $s2, 0x28($sp)
    li $t6, 0x1
    li $t7, 0x2
    li $t8, 0x3
    lui $s1, %hi(riders)
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s0, 0x20($sp)
    sw $a0, 0x88($sp)
    sw $zero, 0x6C($sp)
    sw $t6, 0x70($sp)
    sw $t7, 0x74($sp)
    sw $t8, 0x78($sp)
    addiu $s1, $s1, %lo(riders)
    li $s2, 0x60C
    addiu $t0, $sp, 0x7C
    move $v1, $zero
    li $a3, 0x1
    li $t1, 0x4
1:
    slti $at, $a3, 0x4
    beq $at, $zero, 7f
     move $v0, $a3
    li $t3, 0x4
    subu $a0, $t3, $a3
    sll $t9, $v1, 2
    andi $v1, $a0, 0x1
    addiu $t2, $sp, 0x6C
    beq $v1, $zero, 3f
     addu $s0, $t9, $t2
    sll $t4, $a3, 2
    addu $a1, $t4, $t2
    lw $a0, 0x0($a1)
    lw $v0, 0x0($s0)
    multu $a0, $s2
    mflo $t5
    addu $t6, $s1, $t5
    lb $t7, 0x509($t6)
    multu $v0, $s2
    mflo $t8
    addu $t9, $s1, $t8
    lb $t3, 0x509($t9)
    nop
    slt $at, $t7, $t3
    beq $at, $zero, 2f
     nop
    sw $a0, 0x0($s0)
    sw $v0, 0x0($a1)
2:
    addiu $v0, $a3, 0x1
    beq $v0, $t1, 7f
3:
     sll $t4, $v0, 2
    addiu $t2, $sp, 0x6C
    addu $a0, $t4, $t2
4:
    lw $v0, 0x0($s0)
    lw $a2, 0x0($a0)
    multu $v0, $s2
    mflo $t5
    addu $t6, $s1, $t5
    lb $a1, 0x509($t6)
    multu $a2, $s2
    mflo $t8
    addu $t9, $s1, $t8
    lb $t7, 0x509($t9)
    nop
    slt $at, $t7, $a1
    beq $at, $zero, 5f
     nop
    sw $a2, 0x0($s0)
    sw $v0, 0x0($a0)
    lw $v0, 0x0($s0)
    nop
    sll $t3, $v0, 2
    subu $t3, $t3, $v0
    sll $t3, $t3, 5
    addu $t3, $t3, $v0
    sll $t3, $t3, 2
    subu $t3, $t3, $v0
    sll $t3, $t3, 2
    addu $t4, $s1, $t3
    lb $a1, 0x509($t4)
    nop
5:
    lw $a2, 0x4($a0)
    nop
    multu $a2, $s2
    mflo $t2
    addu $t5, $s1, $t2
    lb $t6, 0x509($t5)
    nop
    slt $at, $t6, $a1
    beq $at, $zero, 6f
     nop
    sw $a2, 0x0($s0)
    sw $v0, 0x4($a0)
6:
    addiu $a0, $a0, 0x8
    bne $a0, $t0, 4b
     nop
7:
    move $v1, $a3
    slti $at, $v1, 0x3
    bne $at, $zero, 1b
     addiu $a3, $a3, 0x1
    lui $v0, %hi(panel_kind)
    lh $v0, %lo(panel_kind)($v0)
    li $at, 0x1
    bne $v0, $zero, 8f
     lui $s6, %hi(loaded_blocks)
    li $s5, 0x78
    li $s4, -0x56
    sh $s4, 0x68($sp)
    sh $s5, 0x6A($sp)
8:
    lh $s4, 0x68($sp)
    lh $s5, 0x6A($sp)
    bne $v0, $at, 9f
     addiu $s6, $s6, %lo(loaded_blocks)
    li $s5, 0x78
    li $s4, -0x48
9:
    li $at, 0x2
    beq $v0, $at, 10f
     li $at, 0x3
    bne $v0, $at, 11f
     nop
10:
    li $s5, -0x8
    li $s4, -0x48
11:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    addiu $a0, $s5, 0x4
    addiu $a1, $s4, 0x4
    sll $t7, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t7, 16
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x50
    lui $s7, %hi(marker_pictures)
    addiu $s7, $s7, %lo(marker_pictures)
    addiu $s0, $sp, 0x78
    li $fp, 0x6
12:
    lw $t4, 0x0($s0)
    lui $at, 0x20                        # 0x00200000
    multu $t4, $s2
    addiu $s3, $s5, -0x8
    mflo $t2
    addu $v1, $s1, $t2
    lw $a0, 0x2FC($v1)
    nop
    and $t5, $a0, $at
    bne $t5, $zero, 13f
     move $a0, $t5
    lb $v0, 0x580($v1)
    nop
    beq $v0, $zero, 14f
     nop
13:
    lb $t6, 0x580($v1)
    lw $a0, 0x2FC($v1)
    addiu $t8, $t6, 0x1
    sb $t8, 0x580($v1)
    lui $at, 0x20                        # 0x00200000
    and $t9, $a0, $at
    lb $v0, 0x580($v1)
    move $a0, $t9
14:
    beq $a0, $zero, 15f
     slti $at, $v0, 0x5
    bne $at, $zero, 15f
     li $t7, 0x4
    sb $t7, 0x580($v1)
    lb $v0, 0x580($v1)
    nop
15:
    slti $at, $v0, 0x6
    bne $at, $zero, 16f
     nop
    sb $zero, 0x580($v1)
    lb $v0, 0x580($v1)
    nop
16:
    beq $v0, $zero, 18f
     nop
    lh $t2, 0x2D8($v1)
    sll $t3, $s3, 16
    beq $t2, $zero, 17f
     sra $s3, $t3, 16
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lw $t6, 0x0($s0)
    sll $a0, $s3, 16
    multu $t6, $s2
    sra $t5, $a0, 16
    move $a0, $t5
    lui $t3, %hi(marker_palettes)
    move $a2, $v0
    mflo $t8
    addu $v1, $s1, $t8
    lbu $t0, 0x10($v1)
    lh $t9, 0x57E($v1)
    multu $t0, $fp
    addu $a1, $t9, $s4
    lb $t4, 0x580($v1)
    sll $t7, $a1, 16
    sra $a1, $t7, 16
    sll $t7, $t0, 1
    sll $t2, $t4, 1
    addu $t5, $s7, $t2
    addu $t3, $t3, $t7
    lhu $t3, %lo(marker_palettes)($t3)
    mflo $t6
    sll $t8, $t6, 1
    addu $t9, $t5, $t8
    lhu $a3, 0x0($t9)
    jal SpriteDrawRecoloured
     sw $t3, 0x10($sp)
    b 20f
     addiu $s0, $s0, -0x4
17:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lw $t2, 0x0($s0)
    sll $a0, $s3, 16
    multu $t2, $s2
    sra $t4, $a0, 16
    move $a0, $t4
    move $a2, $v0
    mflo $t6
    addu $v1, $s1, $t6
    lbu $t2, 0x10($v1)
    lh $t5, 0x57E($v1)
    multu $t2, $fp
    lb $t7, 0x580($v1)
    addu $a1, $t5, $s4
    sll $t8, $a1, 16
    sll $t3, $t7, 1
    addu $t4, $s7, $t3
    sra $a1, $t8, 16
    mflo $t6
    sll $t5, $t6, 1
    addu $t8, $t4, $t5
    lhu $a3, 0x0($t8)
    jal SpriteDraw
     nop
    b 20f
     addiu $s0, $s0, -0x4
18:
    lh $t9, 0x2D8($v1)
    nop
    beq $t9, $zero, 19f
     nop
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lw $t3, 0x0($s0)
    sll $a0, $s5, 16
    multu $t3, $s2
    sra $t7, $a0, 16
    move $a0, $t7
    lui $t5, %hi(marker_palettes)
    move $a2, $v0
    mflo $t2
    addu $v1, $s1, $t2
    lbu $t0, 0x10($v1)
    lh $t6, 0x57E($v1)
    multu $t0, $fp
    addu $a1, $t6, $s4
    lb $t8, 0x580($v1)
    sll $t4, $a1, 16
    sra $a1, $t4, 16
    sll $t4, $t0, 1
    sll $t9, $t8, 1
    addu $t7, $s7, $t9
    addu $t5, $t5, $t4
    lhu $t5, %lo(marker_palettes)($t5)
    mflo $t3
    sll $t2, $t3, 1
    addu $t6, $t7, $t2
    lhu $a3, 0x0($t6)
    jal SpriteDrawRecoloured
     sw $t5, 0x10($sp)
    b 20f
     addiu $s0, $s0, -0x4
19:
    lh $a0, 0x3E($s6)
    jal MemoryAddress
     nop
    lw $t9, 0x0($s0)
    sll $a0, $s5, 16
    multu $t9, $s2
    sra $t8, $a0, 16
    move $a0, $t8
    move $a2, $v0
    mflo $t3
    addu $v1, $s1, $t3
    lbu $t9, 0x10($v1)
    lh $t7, 0x57E($v1)
    multu $t9, $fp
    lb $t4, 0x580($v1)
    addu $a1, $t7, $s4
    sll $t2, $a1, 16
    sll $t5, $t4, 1
    addu $t8, $s7, $t5
    sra $a1, $t2, 16
    mflo $t3
    sll $t7, $t3, 1
    addu $t2, $t8, $t7
    lhu $a3, 0x0($t2)
    jal SpriteDraw
     nop
    addiu $s0, $s0, -0x4
20:
    addiu $t6, $sp, 0x6C
    sltu $at, $s0, $t6
    beq $at, $zero, 12b
     nop
    lw $ra, 0x44($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8007A8EC ProgressMarkersStep
# WHAT IT DOES: Works out how far each rider's marker has come and has the line
#   drawn.
# HOW: The way behind a rider over the course's length, as 0 to 128 pixels.
# Entry: nothing. Exit: marker_y of each rider.
.section .text.ProgressMarkersStep, "ax", @progbits
.globl ProgressMarkersStep
ProgressMarkersStep:
    addiu $sp, $sp, -0x58
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s0, 0x18($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lui $s0, %hi(riders)
    lui $s4, %hi(course_info)
    lui $s5, %hi(course)
    sw $ra, 0x3C($sp)
    addiu $s5, $s5, %lo(course)
    addiu $s4, $s4, %lo(course_info)
    addiu $s0, $s0, %lo(riders)
    move $s1, $zero
    addiu $s2, $sp, 0x50
    addiu $s3, $sp, 0x4C
    li $s6, 0x48
    li $s7, 0x80
    li $fp, 0x4
1:
    move $a0, $s1
    move $a1, $s2
    jal RaceAlongGet
     move $a2, $s3
    lw $v0, 0x50($sp)
    addiu $s1, $s1, 0x1
    bgez $v0, 2f
     nop
    move $v0, $zero
2:
    lh $t7, 0x0($s5)
    sll $t6, $v0, 7
    multu $t7, $s6
    mflo $t8
    addu $t9, $s4, $t8
    lh $t0, 0x0($t9)
    sw $v0, 0x50($sp)
    sll $t1, $t0, 3
    div $zero, $t6, $t1
    bne $t1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $t1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 4f
     nop
    break 6
4:
    mflo $t2
    sh $t2, 0x57E($s0)
    lh $t3, 0x57E($s0)
    nop
    slti $at, $t3, 0x81
    bne $at, $zero, 5f
     nop
    sh $s7, 0x57E($s0)
5:
    bne $s1, $fp, 1b
     addiu $s0, $s0, 0x60C
    lui $t4, %hi(panel_kind)
    lh $t4, %lo(panel_kind)($t4)
    lui $a0, %hi(front_draw_list)
    bne $t4, $zero, 6f
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(ProgressMarkersDraw)
    addiu $a1, $a1, %lo(ProgressMarkersDraw)
    addiu $a0, $a0, %lo(view_front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
    b 7f
     lw $ra, 0x3C($sp)
6:
    lui $a1, %hi(ProgressMarkersDraw)
    addiu $a1, $a1, %lo(ProgressMarkersDraw)
    jal DrawQueueAdd
     move $a2, $zero
    lw $ra, 0x3C($sp)
7:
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
     addiu $sp, $sp, 0x58

# @routine 8007AA50 PanelStep
# WHAT IT DOES: One frame of the panel: turns the coin, runs the clocks and has
#   the chosen panel drawn.
# HOW: A switch over the panel. A shot or an item just taken starts an effect on
#   its picture when its count stands at four. In time attack the lap's time is taken once, when
#   the rider is past the lap's length. Four players' case only does the fourth
#   rider and falls into that of three.
# Entry: nothing. Exit: lap_time and lap_timed the lap's time, time_up set
#   when the time is up.
# @table 800E1824 PanelStep_table
.section .text.PanelStep, "ax", @progbits
.globl PanelStep
PanelStep:
    lui $v0, %hi(coin_frame)
    addiu $v0, $v0, %lo(coin_frame)
    lh $t6, 0x0($v0)
    addiu $sp, $sp, -0x48
    addiu $t7, $t6, 0x1
    sh $t7, 0x0($v0)
    lh $t8, 0x0($v0)
    sw $ra, 0x2C($sp)
    slti $at, $t8, 0xC
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    bne $at, $zero, 1f
     sw $s0, 0x20($sp)
    sh $zero, 0x0($v0)
1:
    lui $t9, %hi(panel_kind)
    lhu $t9, %lo(panel_kind)($t9)
    nop
    sltiu $at, $t9, 0x9
    beq $at, $zero, 39f
     sll $t9, $t9, 2
    lui $at, %hi(PanelStep_table)
    addu $at, $at, $t9
    lw $t9, %lo(PanelStep_table)($at)
    nop
    jr $t9
     nop
2:
    lui $s0, %hi(riders)
    addiu $s0, $s0, %lo(riders)
    lb $v0, 0x513($s0)
    li $s2, 0x4
    beq $v0, $zero, 4f
     nop
    bne $s2, $v0, 3f
     li $a0, -0x20
    li $a1, -0x60
    move $a2, $zero
    move $a3, $zero
    jal ItemFlashMake
     sw $zero, 0x10($sp)
    lb $v0, 0x513($s0)
    nop
3:
    addiu $t0, $v0, -0x1
    sb $t0, 0x513($s0)
4:
    lb $v0, 0x516($s0)
    li $s2, 0x4
    beq $v0, $zero, 6f
     nop
    bne $s2, $v0, 5f
     move $a0, $zero
    li $t1, 0x1
    sw $t1, 0x10($sp)
    li $a1, -0x60
    move $a2, $zero
    jal ItemFlashMake
     move $a3, $zero
    lb $v0, 0x516($s0)
    nop
5:
    addiu $t2, $v0, -0x1
    sb $t2, 0x516($s0)
6:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(PanelOneDraw)
    addiu $a1, $a1, %lo(PanelOneDraw)
    addiu $a0, $a0, %lo(view_front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
    lui $a0, %hi(view_text_list)
    lui $a1, %hi(PanelOneWords)
    addiu $a1, $a1, %lo(PanelOneWords)
    addiu $a0, $a0, %lo(view_text_list)
    jal DrawQueueAdd
     move $a2, $zero
    jal ProgressMarkersStep
     nop
    b 40f
     lw $ra, 0x2C($sp)
7:
    lui $s0, %hi(riders)
    addiu $s0, $s0, %lo(riders)
    move $s1, $zero
    li $s2, 0x4
8:
    lb $v0, 0x513($s0)
    nop
    beq $v0, $zero, 10f
     nop
    bne $s2, $v0, 9f
     li $a0, -0x88
    sll $a2, $s1, 16
    sra $t3, $a2, 16
    move $a2, $t3
    li $a1, -0x30
    move $a3, $zero
    jal ItemFlashMake
     sw $zero, 0x10($sp)
    lb $v0, 0x513($s0)
    nop
9:
    addiu $t4, $v0, -0x1
    sb $t4, 0x513($s0)
10:
    lb $v0, 0x516($s0)
    nop
    beq $v0, $zero, 12f
     nop
    bne $s2, $v0, 11f
     li $a0, -0x68
    sll $a2, $s1, 16
    sra $t5, $a2, 16
    li $t6, 0x1
    sw $t6, 0x10($sp)
    move $a2, $t5
    li $a1, -0x30
    jal ItemFlashMake
     move $a3, $zero
    lb $v0, 0x516($s0)
    nop
11:
    addiu $t7, $v0, -0x1
    sb $t7, 0x516($s0)
12:
    addiu $s1, $s1, 0x1
    li $at, 0x2
    bne $s1, $at, 8b
     addiu $s0, $s0, 0x60C
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(PanelHalfDraw)
    addiu $a1, $a1, %lo(PanelHalfDraw)
    addiu $a0, $a0, %lo(view_front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
    lui $a0, %hi(view_text_list)
    lui $a1, %hi(PanelHalfWords)
    addiu $a1, $a1, %lo(PanelHalfWords)
    addiu $a0, $a0, %lo(view_text_list)
    jal DrawQueueAdd
     move $a2, $zero
    jal ProgressMarkersStep
     nop
    b 40f
     lw $ra, 0x2C($sp)
13:
    lui $s0, %hi(riders)
    addiu $s0, $s0, %lo(riders)
    lb $v0, 0x1737($s0)
    li $s2, 0x4
    beq $v0, $zero, 15f
     nop
    bne $s2, $v0, 14f
     li $a0, -0x10
    li $a1, -0x30
    li $a2, 0x3
    li $a3, 0x1
    jal ItemFlashMake
     sw $zero, 0x10($sp)
    lb $v0, 0x1737($s0)
    nop
14:
    addiu $t8, $v0, -0x1
    sb $t8, 0x1737($s0)
15:
    lb $v0, 0x173A($s0)
    li $s2, 0x4
    beq $v0, $zero, 17f
     nop
    bne $s2, $v0, 16f
     move $a0, $zero
    li $t9, 0x1
    sw $t9, 0x10($sp)
    li $a1, -0x30
    li $a2, 0x3
    jal ItemFlashMake
     li $a3, 0x1
    lb $v0, 0x173A($s0)
    nop
16:
    addiu $t0, $v0, -0x1
    sb $t0, 0x173A($s0)
17:
    lui $s0, %hi(riders)
    li $s2, 0x4
    addiu $s0, $s0, %lo(riders)
    move $s1, $zero
18:
    lb $v0, 0x513($s0)
    nop
    beq $v0, $zero, 20f
     nop
    bne $s2, $v0, 19f
     li $a0, -0x10
    sll $a2, $s1, 16
    sra $t1, $a2, 16
    move $a2, $t1
    li $a1, -0x30
    li $a3, 0x1
    jal ItemFlashMake
     sw $zero, 0x10($sp)
    lb $v0, 0x513($s0)
    nop
19:
    addiu $t2, $v0, -0x1
    sb $t2, 0x513($s0)
20:
    lb $v0, 0x516($s0)
    nop
    beq $v0, $zero, 22f
     nop
    bne $s2, $v0, 21f
     move $a0, $zero
    sll $a2, $s1, 16
    sra $t3, $a2, 16
    li $t4, 0x1
    sw $t4, 0x10($sp)
    move $a2, $t3
    li $a1, -0x30
    jal ItemFlashMake
     li $a3, 0x1
    lb $v0, 0x516($s0)
    nop
21:
    addiu $t5, $v0, -0x1
    sb $t5, 0x516($s0)
22:
    addiu $s1, $s1, 0x1
    li $at, 0x3
    bne $s1, $at, 18b
     addiu $s0, $s0, 0x60C
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(PanelQuarterDraw)
    addiu $a1, $a1, %lo(PanelQuarterDraw)
    addiu $a0, $a0, %lo(view_front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
    lui $a0, %hi(view_text_list)
    lui $a1, %hi(PanelQuarterWords)
    addiu $a1, $a1, %lo(PanelQuarterWords)
    addiu $a0, $a0, %lo(view_text_list)
    jal DrawQueueAdd
     move $a2, $zero
    jal ProgressMarkersStep
     nop
    lui $t6, %hi(panel_kind)
    lh $t6, %lo(panel_kind)($t6)
    li $at, 0x2
    bne $t6, $at, 39f
     lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PanelEmptyQuarterDraw)
    addiu $a1, $a1, %lo(PanelEmptyQuarterDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
    b 40f
     lw $ra, 0x2C($sp)
23:
    lui $t7, %hi(scene_signal)
    lw $t7, %lo(scene_signal)($t7)
    nop
    andi $t8, $t7, 0x3
    bne $t8, $zero, 24f
     nop
    jal ClockUpStep
     nop
    lui $s0, %hi(lap_timed)
    addiu $s0, $s0, %lo(lap_timed)
    lbu $t9, 0x0($s0)
    move $a0, $zero
    bne $t9, $zero, 24f
     addiu $a1, $sp, 0x40
    jal RaceAlongGet
     addiu $a2, $sp, 0x3C
    lui $t0, %hi(course)
    lh $t0, %lo(course)($t0)
    lui $t2, %hi(course_info+0x3C)
    sll $t1, $t0, 3
    addu $t1, $t1, $t0
    sll $t1, $t1, 3
    addu $t2, $t2, $t1
    lh $t2, %lo(course_info+0x3C)($t2)
    lw $t4, 0x40($sp)
    sll $t3, $t2, 3
    slt $at, $t3, $t4
    beq $at, $zero, 24f
     lui $t5, %hi(clock_up)
    lw $t5, %lo(clock_up)($t5)
    lui $at, %hi(lap_time)
    li $t6, 0x1
    lui $a0, %hi(RecordBannerInit)
    sw $t5, %lo(lap_time)($at)
    sb $t6, 0x0($s0)
    addiu $a0, $a0, %lo(RecordBannerInit)
    move $a1, $zero
    jal ObjectMake
     move $a2, $zero
24:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(PanelTimeAttackDraw)
    addiu $a1, $a1, %lo(PanelTimeAttackDraw)
    addiu $a0, $a0, %lo(view_front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
    lui $a0, %hi(view_text_list)
    lui $a1, %hi(PanelTimeAttackWords)
    addiu $a1, $a1, %lo(PanelTimeAttackWords)
    addiu $a0, $a0, %lo(view_text_list)
    jal DrawQueueAdd
     move $a2, $zero
    b 40f
     lw $ra, 0x2C($sp)
25:
    lui $t7, %hi(scene_signal)
    lw $t7, %lo(scene_signal)($t7)
    nop
    andi $t8, $t7, 0x3
    bne $t8, $zero, 26f
     nop
    jal ClockUpStep
     nop
26:
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    lui $t1, %hi(speed_game_targets)
    addiu $t1, $t1, %lo(speed_game_targets)
    lui $a1, %hi(clock_up)
    sll $t0, $t9, 2
    addu $a0, $t0, $t1
    addiu $a1, $a1, %lo(clock_up)
    jal TimeCompare
     addiu $a2, $sp, 0x38
    beq $v0, $zero, 27f
     lui $a0, %hi(view_front_draw_list)
    li $t2, 0x1
    lui $at, %hi(time_up)
    sb $t2, %lo(time_up)($at)
27:
    lui $a1, %hi(PanelSpeedGameDraw)
    addiu $a1, $a1, %lo(PanelSpeedGameDraw)
    addiu $a0, $a0, %lo(view_front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
    lui $a0, %hi(view_text_list)
    lui $a1, %hi(PanelSpeedGameWords)
    addiu $a1, $a1, %lo(PanelSpeedGameWords)
    addiu $a0, $a0, %lo(view_text_list)
    jal DrawQueueAdd
     move $a2, $zero
    b 40f
     lw $ra, 0x2C($sp)
28:
    lui $t3, %hi(scene_signal)
    lw $t3, %lo(scene_signal)($t3)
    nop
    andi $t4, $t3, 0x3
    bne $t4, $zero, 29f
     nop
    jal ClockDownStep
     nop
29:
    lui $v0, %hi(clock_down)
    addiu $v0, $v0, %lo(clock_down)
    lb $t5, 0x0($v0)
    lui $a0, %hi(view_front_draw_list)
    bne $t5, $zero, 30f
     addiu $a0, $a0, %lo(view_front_draw_list)
    lb $t6, 0x1($v0)
    nop
    bne $t6, $zero, 30f
     nop
    lh $t7, 0x2($v0)
    li $t8, 0x1
    bne $t7, $zero, 30f
     lui $at, %hi(time_up)
    sb $t8, %lo(time_up)($at)
30:
    lui $a1, %hi(PanelShotGameDraw)
    addiu $a1, $a1, %lo(PanelShotGameDraw)
    jal DrawQueueAdd
     move $a2, $zero
    lui $a0, %hi(view_text_list)
    lui $a1, %hi(PanelShotGameWords)
    addiu $a1, $a1, %lo(PanelShotGameWords)
    addiu $a0, $a0, %lo(view_text_list)
    jal DrawQueueAdd
     move $a2, $zero
    b 40f
     lw $ra, 0x2C($sp)
31:
    lui $t9, %hi(scene_signal)
    lw $t9, %lo(scene_signal)($t9)
    nop
    andi $t0, $t9, 0x3
    bne $t0, $zero, 32f
     nop
    jal ClockDownStep
     nop
32:
    lui $v0, %hi(clock_down)
    addiu $v0, $v0, %lo(clock_down)
    lb $t1, 0x0($v0)
    lui $a0, %hi(view_front_draw_list)
    bne $t1, $zero, 33f
     addiu $a0, $a0, %lo(view_front_draw_list)
    lb $t2, 0x1($v0)
    nop
    bne $t2, $zero, 33f
     nop
    lh $t3, 0x2($v0)
    li $t4, 0x1
    bne $t3, $zero, 33f
     lui $at, %hi(time_up)
    sb $t4, %lo(time_up)($at)
33:
    lui $a1, %hi(PanelTrickGameDraw)
    addiu $a1, $a1, %lo(PanelTrickGameDraw)
    jal DrawQueueAdd
     move $a2, $zero
    lui $a0, %hi(view_text_list)
    lui $a1, %hi(PanelTrickGameWords)
    addiu $a1, $a1, %lo(PanelTrickGameWords)
    addiu $a0, $a0, %lo(view_text_list)
    jal DrawQueueAdd
     move $a2, $zero
    b 40f
     lw $ra, 0x2C($sp)
34:
    lui $s0, %hi(riders)
    addiu $s0, $s0, %lo(riders)
    lb $v0, 0x513($s0)
    li $s2, 0x4
    beq $v0, $zero, 36f
     nop
    bne $s2, $v0, 35f
     li $a0, -0x20
    li $a1, -0x60
    move $a2, $zero
    move $a3, $zero
    jal ItemFlashMake
     sw $zero, 0x10($sp)
    lb $v0, 0x513($s0)
    nop
35:
    addiu $t5, $v0, -0x1
    sb $t5, 0x513($s0)
36:
    lb $v0, 0x516($s0)
    li $s2, 0x4
    beq $v0, $zero, 38f
     nop
    bne $s2, $v0, 37f
     move $a0, $zero
    li $t6, 0x1
    sw $t6, 0x10($sp)
    li $a1, -0x60
    move $a2, $zero
    jal ItemFlashMake
     move $a3, $zero
    lb $v0, 0x516($s0)
    nop
37:
    addiu $t7, $v0, -0x1
    sb $t7, 0x516($s0)
38:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(PanelShortDraw)
    addiu $a1, $a1, %lo(PanelShortDraw)
    addiu $a0, $a0, %lo(view_front_draw_list)
    jal DrawQueueAdd
     move $a2, $zero
39:
    lw $ra, 0x2C($sp)
40:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48
.section .rodata.PanelStep_table, "a", @progbits
PanelStep_table:
    .word 2b
    .word 7b
    .word 17b
    .word 13b
    .word 23b
    .word 25b
    .word 28b
    .word 31b
    .word 34b

# @routine 8007B130 TimeCompare
# WHAT IT DOES: Compares two times and gives how far apart they are.
# HOW: Makes each a count of hundredths in 8.8, without the part below a
#   hundredth, and splits the difference again. The minutes are taken modulo 99.
# Entry: the times a and b, where the difference goes. Exit: 1 when a is the
#   shorter, else 0.
.section .text.TimeCompare, "ax", @progbits
.globl TimeCompare
TimeCompare:
    lb $t8, 0x1($a0)
    li $a3, 0x6400
    multu $t8, $a3
    lb $t2, 0x0($a0)
    lui $t0, 0x17                        # 0x00177000
    ori $t0, $t0, 0x7000
    lh $t6, 0x2($a0)
    lh $t4, 0x2($a1)
    andi $t7, $t6, 0xFF00
    lb $t6, 0x1($a1)
    andi $t5, $t4, 0xFF00
    li $a0, 0x1
    mflo $t9
    addu $t1, $t7, $t9
    lb $t9, 0x0($a1)
    multu $t2, $t0
    mflo $t3
    addu $v1, $t1, $t3
    nop
    multu $t6, $a3
    mflo $t8
    addu $t7, $t5, $t8
    nop
    multu $t9, $t0
    mflo $t2
    addu $v0, $t7, $t2
    slt $at, $v1, $v0
    bne $at, $zero, 1f
     nop
    move $a0, $zero
    b 2f
     subu $v1, $v1, $v0
1:
    subu $v1, $v0, $v1
2:
    div $zero, $v1, $a3
    li $a1, 0x3C
    bne $a3, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a3, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 4f
     nop
    break 6
4:
    move $v0, $a0
    mfhi $t1
    mflo $v1
    sh $t1, 0x2($a2)
    nop
    div $zero, $v1, $a1
    bne $a1, $zero, 5f
     nop
    break 7
5:
    li $at, -0x1
    bne $a1, $at, 6f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 6f
     nop
    break 6
6:
    li $at, 0x63
    mfhi $t3
    mflo $v1
    sb $t3, 0x1($a2)
    nop
    div $zero, $v1, $at
    mfhi $t4
    sb $t4, 0x0($a2)
    jr $ra
     nop
