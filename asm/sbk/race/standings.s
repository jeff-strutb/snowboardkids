# The end of a race between players: the four riders by place, each with the
# races won so far and whose rider it is.

.set noreorder
.set noat
.set nomacro

# @routine 80058C00 StandingsDrawPictures
# WHAT IT DOES: Draws the riders by place: number, ending, portrait and frame.
# HOW: Four pictures for each place that has a rider, laid out in two columns;
#   through the fade while the screen fades in.
# Entry: the object. Exit: nothing.
.section .text.StandingsDrawPictures, "ax", @progbits
.globl StandingsDrawPictures
StandingsDrawPictures:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x20($sp)
    lh $t7, 0x18($a0)
    li $at, 0xFF
    beq $t7, $at, 1f
     lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
    lw $v0, 0x0($a3)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($a3)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($a3)
    lui $t1, 0xFC11                      # 0xFC119623
    addiu $t0, $v0, 0x8
    sw $t0, 0x0($a3)
    lui $t2, 0xFF2F                      # 0xFF2FFFFF
    ori $t2, $t2, 0xFFFF
    ori $t1, $t1, 0x9623
    sw $t1, 0x0($v0)
    sw $t2, 0x4($v0)
    lw $v0, 0x0($a3)
    lui $t4, 0xB900                      # 0xB900031D
    addiu $t3, $v0, 0x8
    sw $t3, 0x0($a3)
    lui $t5, 0x50                        # 0x00504240
    ori $t5, $t5, 0x4240
    ori $t4, $t4, 0x31D
    sw $t4, 0x0($v0)
    sw $t5, 0x4($v0)
    lw $v0, 0x0($a3)
    lui $t7, 0xFA00                      # 0xFA000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($a3)
    sw $t7, 0x0($v0)
    lw $t8, 0x20($sp)
    li $at, -0x100
    lh $t9, 0x18($t8)
    nop
    andi $t0, $t9, 0xFF
    or $t1, $t0, $at
    sw $t1, 0x4($v0)
1:
    lw $t2, 0x20($sp)
    lui $a3, %hi(gfx_next)
    lb $t3, 0x1C($t2)
    li $at, -0x1
    beq $t3, $at, 2f
     addiu $a3, $a3, %lo(gfx_next)
    lui $s0, %hi(loaded_blocks)
    addiu $s0, $s0, %lo(loaded_blocks)
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, -0x50
    move $a2, $v0
    jal SpriteDraw
     move $a3, $zero
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, -0x68
    li $a1, -0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x48
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    lw $t4, 0x20($sp)
    lui $a3, %hi(riders+0x10)
    lb $t5, 0x1C($t4)
    li $a0, -0x54
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $a3, $a3, $t6
    lbu $a3, %lo(riders+0x10)($a3)
    li $a1, -0x50
    addiu $a3, $a3, 0x41
    andi $t7, $a3, 0xFFFF
    move $a3, $t7
    jal SpriteDrawFullPalette
     move $a2, $v0
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x40
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4C
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
2:
    lw $t8, 0x20($sp)
    lui $s0, %hi(loaded_blocks)
    lb $t9, 0x1D($t8)
    li $at, -0x1
    beq $t9, $at, 3f
     addiu $s0, $s0, %lo(loaded_blocks)
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, 0x8
    li $a1, -0x30
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x1
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, 0x28
    li $a1, -0x20
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x49
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    lw $t0, 0x20($sp)
    lui $a3, %hi(riders+0x10)
    lb $t1, 0x1D($t0)
    li $a0, 0x3C
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addu $a3, $a3, $t2
    lbu $a3, %lo(riders+0x10)($a3)
    li $a1, -0x30
    addiu $a3, $a3, 0x41
    andi $t3, $a3, 0xFFFF
    move $a3, $t3
    jal SpriteDrawFullPalette
     move $a2, $v0
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, 0x60
    li $a1, -0x20
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4C
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
3:
    lw $t4, 0x20($sp)
    li $at, -0x1
    lb $t5, 0x1E($t4)
    nop
    beq $t5, $at, 4f
     lw $t0, 0x20($sp)
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, -0x88
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x2
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, -0x68
    move $a1, $zero
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4A
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    lw $t6, 0x20($sp)
    lui $a3, %hi(riders+0x10)
    lb $t7, 0x1E($t6)
    li $a0, -0x54
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $a3, $a3, $t8
    lbu $a3, %lo(riders+0x10)($a3)
    li $a1, -0x10
    addiu $a3, $a3, 0x41
    andi $t9, $a3, 0xFFFF
    move $a3, $t9
    jal SpriteDrawFullPalette
     move $a2, $v0
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, -0x30
    move $a1, $zero
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4C
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
    lw $t0, 0x20($sp)
4:
    li $at, -0x1
    lb $t1, 0x1F($t0)
    nop
    beq $t1, $at, 5f
     lw $t6, 0x20($sp)
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, 0x8
    li $a1, 0x10
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x3
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, 0x28
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4B
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    lw $t2, 0x20($sp)
    lui $a3, %hi(riders+0x10)
    lb $t3, 0x1F($t2)
    li $a0, 0x3C
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addu $a3, $a3, $t4
    lbu $a3, %lo(riders+0x10)($a3)
    li $a1, 0x10
    addiu $a3, $a3, 0x41
    andi $t5, $a3, 0xFFFF
    move $a3, $t5
    jal SpriteDrawFullPalette
     move $a2, $v0
    lh $a0, 0x3E($s0)
    jal MemoryAddress
     nop
    li $a0, 0x60
    li $a1, 0x20
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4C
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
    lw $t6, 0x20($sp)
5:
    li $at, 0xFF
    lh $t7, 0x18($t6)
    lui $t9, 0x600                       # 0x06000000
    beq $t7, $at, 6f
     lui $t0, %hi(flat_dl)
    lw $v0, 0x0($a3)
    addiu $t0, $t0, %lo(flat_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($a3)
    sw $t0, 0x4($v0)
    sw $t9, 0x0($v0)
6:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005905C StandingsDrawWords
# WHAT IT DOES: Draws the words beside the riders: races won, and "1P" to "4P" or
#   "COM".
# HOW: The winner's count blinks between two colours.
# Entry: the object. Exit: nothing.
.section .text.StandingsDrawWords, "ax", @progbits
.globl StandingsDrawWords
StandingsDrawWords:
    addiu $sp, $sp, -0xA0
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lh $t6, 0x18($a0)
    li $at, 0xFF
    beq $t6, $at, 1f
     move $s0, $a0
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
    lw $v0, 0x0($a3)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($a3)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($a3)
    lui $t0, 0xFC11                      # 0xFC119623
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($a3)
    lui $t1, 0xFF2F                      # 0xFF2FFFFF
    ori $t1, $t1, 0xFFFF
    ori $t0, $t0, 0x9623
    sw $t0, 0x0($v0)
    sw $t1, 0x4($v0)
    lw $v0, 0x0($a3)
    lui $t3, 0xB900                      # 0xB900031D
    addiu $t2, $v0, 0x8
    sw $t2, 0x0($a3)
    lui $t4, 0x50                        # 0x00504240
    ori $t4, $t4, 0x4240
    ori $t3, $t3, 0x31D
    sw $t3, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($a3)
    lui $t6, 0xFA00                      # 0xFA000000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($a3)
    sw $t6, 0x0($v0)
    lh $t7, 0x18($s0)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v0)
1:
    lb $v0, 0x1C($s0)
    lui $a3, %hi(gfx_next)
    li $at, -0x1
    beq $v0, $at, 5f
     addiu $a3, $a3, %lo(gfx_next)
    sll $t0, $v0, 2
    subu $t0, $t0, $v0
    sll $t0, $t0, 5
    addu $t0, $t0, $v0
    sll $t0, $t0, 2
    subu $t0, $t0, $v0
    sll $t0, $t0, 2
    lui $a2, %hi(riders+0x18)
    addu $a2, $a2, $t0
    addiu $s1, $sp, 0x38
    lh $a2, %lo(riders+0x18)($a2)
    lui $a1, %hi(D_800E128C)
    addiu $a1, $a1, %lo(D_800E128C)
    jal sprintf
     move $a0, $s1
    lui $t1, %hi(frames_built)
    lh $t1, %lo(frames_built)($t1)
    li $a0, -0x20
    andi $t2, $t1, 0x1
    beq $t2, $zero, 2f
     li $a1, -0x38
    li $a0, -0x20
    li $a1, -0x38
    move $a2, $s1
    jal SmallLettersWrite
     li $a3, 0x6
    b 3f
     lb $t3, 0x1C($s0)
2:
    move $a2, $s1
    jal SmallLettersWrite
     move $a3, $zero
    lb $t3, 0x1C($s0)
3:
    lui $t5, %hi(riders)
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addiu $t5, $t5, %lo(riders)
    addu $v0, $t4, $t5
    lbu $t6, 0x4($v0)
    li $a0, -0x30
    bne $t6, $zero, 4f
     li $a1, -0x48
    lhu $a2, 0x0($v0)
    lui $a1, %hi(D_800E1290)
    addiu $a1, $a1, %lo(D_800E1290)
    move $a0, $s1
    jal sprintf
     addiu $a2, $a2, 0x1
    li $a0, -0x30
    li $a1, -0x48
    move $a2, $s1
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a3, %hi(gfx_next)
    b 5f
     addiu $a3, $a3, %lo(gfx_next)
4:
    lui $a2, %hi(D_800E1294)
    addiu $a2, $a2, %lo(D_800E1294)
    jal SmallLettersWrite
     li $a3, 0x4
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
5:
    lb $v0, 0x1D($s0)
    li $at, -0x1
    beq $v0, $at, 7f
     addiu $s1, $sp, 0x38
    sll $t7, $v0, 2
    subu $t7, $t7, $v0
    sll $t7, $t7, 5
    addu $t7, $t7, $v0
    sll $t7, $t7, 2
    subu $t7, $t7, $v0
    sll $t7, $t7, 2
    lui $a2, %hi(riders+0x18)
    addu $a2, $a2, $t7
    lh $a2, %lo(riders+0x18)($a2)
    lui $a1, %hi(D_800E1298)
    addiu $a1, $a1, %lo(D_800E1298)
    jal sprintf
     move $a0, $s1
    li $a0, 0x70
    li $a1, -0x18
    move $a2, $s1
    jal SmallLettersWrite
     li $a3, 0x6
    lb $t8, 0x1D($s0)
    lui $t0, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t0, $t0, %lo(riders)
    addu $v0, $t9, $t0
    lbu $t1, 0x4($v0)
    li $a0, 0x60
    bne $t1, $zero, 6f
     li $a1, -0x28
    lhu $a2, 0x0($v0)
    lui $a1, %hi(D_800E129C)
    addiu $a1, $a1, %lo(D_800E129C)
    move $a0, $s1
    jal sprintf
     addiu $a2, $a2, 0x1
    li $a0, 0x60
    li $a1, -0x28
    move $a2, $s1
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a3, %hi(gfx_next)
    b 7f
     addiu $a3, $a3, %lo(gfx_next)
6:
    lui $a2, %hi(D_800E12A0)
    addiu $a2, $a2, %lo(D_800E12A0)
    jal SmallLettersWrite
     li $a3, 0x4
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
7:
    lb $v0, 0x1E($s0)
    li $at, -0x1
    beq $v0, $at, 9f
     move $a0, $s1
    sll $t2, $v0, 2
    subu $t2, $t2, $v0
    sll $t2, $t2, 5
    addu $t2, $t2, $v0
    sll $t2, $t2, 2
    subu $t2, $t2, $v0
    sll $t2, $t2, 2
    lui $a2, %hi(riders+0x18)
    addu $a2, $a2, $t2
    lh $a2, %lo(riders+0x18)($a2)
    lui $a1, %hi(D_800E12A4)
    jal sprintf
     addiu $a1, $a1, %lo(D_800E12A4)
    li $a0, -0x20
    li $a1, 0x8
    move $a2, $s1
    jal SmallLettersWrite
     li $a3, 0x6
    lb $t3, 0x1E($s0)
    lui $t5, %hi(riders)
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 2
    addiu $t5, $t5, %lo(riders)
    addu $v0, $t4, $t5
    lbu $t6, 0x4($v0)
    li $a0, -0x30
    bne $t6, $zero, 8f
     li $a1, -0x8
    lhu $a2, 0x0($v0)
    lui $a1, %hi(D_800E12A8)
    addiu $a1, $a1, %lo(D_800E12A8)
    move $a0, $s1
    jal sprintf
     addiu $a2, $a2, 0x1
    li $a0, -0x30
    li $a1, -0x8
    move $a2, $s1
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a3, %hi(gfx_next)
    b 9f
     addiu $a3, $a3, %lo(gfx_next)
8:
    lui $a2, %hi(D_800E12AC)
    addiu $a2, $a2, %lo(D_800E12AC)
    jal SmallLettersWrite
     li $a3, 0x4
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
9:
    lb $v0, 0x1F($s0)
    li $at, -0x1
    beq $v0, $at, 11f
     move $a0, $s1
    sll $t7, $v0, 2
    subu $t7, $t7, $v0
    sll $t7, $t7, 5
    addu $t7, $t7, $v0
    sll $t7, $t7, 2
    subu $t7, $t7, $v0
    sll $t7, $t7, 2
    lui $a2, %hi(riders+0x18)
    addu $a2, $a2, $t7
    lh $a2, %lo(riders+0x18)($a2)
    lui $a1, %hi(D_800E12B0)
    jal sprintf
     addiu $a1, $a1, %lo(D_800E12B0)
    li $a0, 0x70
    li $a1, 0x28
    move $a2, $s1
    jal SmallLettersWrite
     li $a3, 0x6
    lb $t8, 0x1F($s0)
    lui $t0, %hi(riders)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t0, $t0, %lo(riders)
    addu $v0, $t9, $t0
    lbu $t1, 0x4($v0)
    li $a0, 0x60
    bne $t1, $zero, 10f
     li $a1, 0x18
    lhu $a2, 0x0($v0)
    lui $a1, %hi(D_800E12B4)
    addiu $a1, $a1, %lo(D_800E12B4)
    move $a0, $s1
    jal sprintf
     addiu $a2, $a2, 0x1
    li $a0, 0x60
    li $a1, 0x18
    move $a2, $s1
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a3, %hi(gfx_next)
    b 11f
     addiu $a3, $a3, %lo(gfx_next)
10:
    lui $a2, %hi(D_800E12B8)
    addiu $a2, $a2, %lo(D_800E12B8)
    jal SmallLettersWrite
     li $a3, 0x4
    lui $a3, %hi(gfx_next)
    addiu $a3, $a3, %lo(gfx_next)
11:
    lh $t2, 0x18($s0)
    li $at, 0xFF
    beq $t2, $at, 12f
     lui $t4, 0x600                       # 0x06000000
    lw $v0, 0x0($a3)
    lui $t5, %hi(flat_dl)
    addiu $t3, $v0, 0x8
    sw $t3, 0x0($a3)
    addiu $t5, $t5, %lo(flat_dl)
    sw $t5, 0x4($v0)
    sw $t4, 0x0($v0)
12:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 80059518 StandingsSort
# WHAT IT DOES: Sorts the riders by place and leaves out who has not finished.
# HOW: Exchanges until the places rise; a rider without the finished flag gives
#   way to -1.
# Entry: the object. Exit: nothing.
.section .text.StandingsSort, "ax", @progbits
.globl StandingsSort
StandingsSort:
    addiu $sp, $sp, -0x8
    sw $s0, 0x4($sp)
    move $v0, $zero
    move $a3, $a0
1:
    sb $v0, 0x1C($a3)
    addiu $v0, $v0, 0x1
    slti $at, $v0, 0x4
    bne $at, $zero, 1b
     addiu $a3, $a3, 0x1
    lui $t5, %hi(riders)
    addiu $t5, $t5, %lo(riders)
    move $v0, $zero
    li $s0, 0x60C
    li $t4, 0x4
2:
    addiu $v1, $v0, 0x1
    slti $at, $v1, 0x4
    beq $at, $zero, 11f
     move $a1, $v1
    addu $a3, $a0, $v0
    subu $v0, $t4, $v1
    andi $t6, $v0, 0x3
    beq $t6, $zero, 5f
     addu $a2, $t6, $v1
    addu $t1, $a0, $a1
3:
    lb $t3, 0x1C($t1)
    lb $t0, 0x1C($a3)
    multu $t3, $s0
    addiu $a1, $a1, 0x1
    mflo $t7
    addu $t8, $t5, $t7
    lb $t9, 0x509($t8)
    multu $t0, $s0
    mflo $t6
    addu $t7, $t5, $t6
    lb $t8, 0x509($t7)
    nop
    slt $at, $t9, $t8
    beq $at, $zero, 4f
     nop
    sb $t3, 0x1C($a3)
    sb $t0, 0x1C($t1)
4:
    bne $a2, $a1, 3b
     addiu $t1, $t1, 0x1
    beq $a1, $t4, 11f
5:
     addu $t1, $a0, $a1
6:
    lb $t0, 0x1C($a3)
    lb $t3, 0x1C($t1)
    multu $t0, $s0
    addiu $a1, $a1, 0x4
    mflo $t6
    addu $t7, $t5, $t6
    lb $t2, 0x509($t7)
    multu $t3, $s0
    mflo $t9
    addu $t8, $t5, $t9
    lb $t6, 0x509($t8)
    nop
    slt $at, $t6, $t2
    beq $at, $zero, 7f
     nop
    sb $t3, 0x1C($a3)
    sb $t0, 0x1C($t1)
    lb $t0, 0x1C($a3)
    nop
    sll $t7, $t0, 2
    subu $t7, $t7, $t0
    sll $t7, $t7, 5
    addu $t7, $t7, $t0
    sll $t7, $t7, 2
    subu $t7, $t7, $t0
    sll $t7, $t7, 2
    addu $t9, $t5, $t7
    lb $t2, 0x509($t9)
    nop
7:
    lb $a2, 0x1D($t1)
    nop
    multu $a2, $s0
    mflo $t8
    addu $t6, $t5, $t8
    lb $t7, 0x509($t6)
    nop
    slt $at, $t7, $t2
    beq $at, $zero, 8f
     nop
    sb $a2, 0x1C($a3)
    sb $t0, 0x1D($t1)
    lb $t0, 0x1C($a3)
    nop
    sll $t9, $t0, 2
    subu $t9, $t9, $t0
    sll $t9, $t9, 5
    addu $t9, $t9, $t0
    sll $t9, $t9, 2
    subu $t9, $t9, $t0
    sll $t9, $t9, 2
    addu $t8, $t5, $t9
    lb $t2, 0x509($t8)
    nop
8:
    lb $a2, 0x1E($t1)
    nop
    multu $a2, $s0
    mflo $t6
    addu $t7, $t5, $t6
    lb $t9, 0x509($t7)
    nop
    slt $at, $t9, $t2
    beq $at, $zero, 9f
     nop
    sb $a2, 0x1C($a3)
    sb $t0, 0x1E($t1)
    lb $t0, 0x1C($a3)
    nop
    sll $t8, $t0, 2
    subu $t8, $t8, $t0
    sll $t8, $t8, 5
    addu $t8, $t8, $t0
    sll $t8, $t8, 2
    subu $t8, $t8, $t0
    sll $t8, $t8, 2
    addu $t6, $t5, $t8
    lb $t2, 0x509($t6)
    nop
9:
    lb $a2, 0x1F($t1)
    nop
    multu $a2, $s0
    mflo $t7
    addu $t9, $t5, $t7
    lb $t8, 0x509($t9)
    nop
    slt $at, $t8, $t2
    beq $at, $zero, 10f
     nop
    sb $a2, 0x1C($a3)
    sb $t0, 0x1F($t1)
10:
    bne $a1, $t4, 6b
     addiu $t1, $t1, 0x4
11:
    slti $at, $v1, 0x3
    bne $at, $zero, 2b
     move $v0, $v1
    lb $t6, 0x1C($a0)
    move $v0, $a0
    multu $t6, $s0
    li $v1, -0x1
    mflo $t7
    addu $t9, $t5, $t7
    lw $t8, 0x2FC($t9)
    nop
    andi $t6, $t8, 0x40
    bne $t6, $zero, 12f
     nop
    sb $v1, 0x1C($a0)
12:
    lb $t7, 0x1D($v0)
    li $v1, -0x1
    multu $t7, $s0
    mflo $t9
    addu $t8, $t5, $t9
    lw $t6, 0x2FC($t8)
    nop
    andi $t7, $t6, 0x40
    bne $t7, $zero, 13f
     nop
    sb $v1, 0x1D($v0)
13:
    lb $t9, 0x1E($v0)
    nop
    multu $t9, $s0
    mflo $t8
    addu $t6, $t5, $t8
    lw $t7, 0x2FC($t6)
    nop
    andi $t9, $t7, 0x40
    bne $t9, $zero, 14f
     nop
    sb $v1, 0x1E($v0)
14:
    lb $t8, 0x1F($v0)
    nop
    multu $t8, $s0
    mflo $t6
    addu $t7, $t5, $t6
    lw $t9, 0x2FC($t7)
    nop
    andi $t8, $t9, 0x40
    bne $t8, $zero, 15f
     lw $s0, 0x4($sp)
    sb $v1, 0x1F($v0)
    lw $s0, 0x4($sp)
15:
    jr $ra
     addiu $sp, $sp, 0x8

# @routine 80059804 StandingsEnd
# WHAT IT DOES: Shows the standings until the race is taken down.
# HOW: Sorts again each frame, as riders may still come in.
# Entry: the object. Exit: nothing.
.section .text.StandingsEnd, "ax", @progbits
.globl StandingsEnd
StandingsEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    jal StandingsSort
     sw $a0, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(StandingsDrawPictures)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(StandingsDrawPictures)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(StandingsDrawWords)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(StandingsDrawWords)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80059854 StandingsAwaitButton
# WHAT IT DOES: Shows the standings until any player presses A.
# HOW: The first to press sets the flag that ends the results.
# Entry: the object. Exit: nothing.
.section .text.StandingsAwaitButton, "ax", @progbits
.globl StandingsAwaitButton
StandingsAwaitButton:
    addiu $sp, $sp, -0x30
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    sw $s4, 0x28($sp)
    sw $s0, 0x18($sp)
    move $s4, $a0
    sw $ra, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    blez $v1, 3f
     move $s0, $zero
    lui $s1, %hi(buttons_pressed)
    lui $s3, %hi(scene_signal)
    addiu $s3, $s3, %lo(scene_signal)
    addiu $s1, $s1, %lo(buttons_pressed)
1:
    lw $t6, 0x0($s1)
    nop
    andi $t7, $t6, 0x8000
    beq $t7, $zero, 2f
     nop
    lw $v0, 0x0($s3)
    li $a0, 0x18
    andi $t8, $v0, 0x10
    bne $t8, $zero, 2f
     ori $t9, $v0, 0x10
    lui $s2, %hi(StandingsEnd)
    sw $t9, 0x0($s3)
    addiu $s2, $s2, %lo(StandingsEnd)
    jal SoundPlay
     li $a1, 0x32
    move $a0, $s4
    jal ObjectSetUpdate
     move $a1, $s2
    lui $v1, %hi(player_count)
    lbu $v1, %lo(player_count)($v1)
    nop
2:
    addiu $s0, $s0, 0x1
    slt $at, $s0, $v1
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x4
3:
    jal StandingsSort
     move $a0, $s4
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(StandingsDrawPictures)
    addiu $a1, $a1, %lo(StandingsDrawPictures)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s4
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(StandingsDrawWords)
    addiu $a1, $a1, %lo(StandingsDrawWords)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s4
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80059950 StandingsFadeIn
# WHAT IT DOES: Fades the standings in.
# HOW: 16 steps. The timer it sets is not used.
# Entry: the object. Exit: nothing.
.section .text.StandingsFadeIn, "ax", @progbits
.globl StandingsFadeIn
StandingsFadeIn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x18($a0)
    move $s0, $a0
    addiu $t7, $t6, 0x10
    sh $t7, 0x18($a0)
    lh $t8, 0x18($a0)
    li $t9, 0x96
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     li $t0, 0xFF
    lui $a1, %hi(StandingsAwaitButton)
    sh $t9, 0x1A($a0)
    sh $t0, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(StandingsAwaitButton)
1:
    jal StandingsSort
     move $a0, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(StandingsDrawPictures)
    addiu $a1, $a1, %lo(StandingsDrawPictures)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(StandingsDrawWords)
    addiu $a1, $a1, %lo(StandingsDrawWords)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800599DC StandingsInit
# WHAT IT DOES: Sets up the standings.
# HOW: Starts the fade.
# Entry: the object. Exit: nothing.
.section .text.StandingsInit, "ax", @progbits
.globl StandingsInit
StandingsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(StandingsFadeIn)
    sh $zero, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(StandingsFadeIn)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
