# The end of the course where a rider picks up speed fans: the time against the
# target, the prizes for it and for the fans, and the course's five best
# times. The prizes run into the player's money.

.set noreorder
.set noat
.set nomacro

# @routine 8005B8E8 FanScreenDrawTime
# WHAT IT DOES: Draws the time just ridden.
# HOW: Through the fade while the screen fades in.
# Entry: the object. Exit: nothing.
.section .text.FanScreenDrawTime, "ax", @progbits
.globl FanScreenDrawTime
FanScreenDrawTime:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t7, 0x1C($a0)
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
    lh $t9, 0x1C($t8)
    nop
    andi $t0, $t9, 0xFF
    or $t1, $t0, $at
    sw $t1, 0x4($v0)
1:
    addiu $a0, $a0, %lo(clock_up)
    li $a1, -0x68
    li $a2, -0x37
    jal LapScreenDrawTime
     li $a3, 0xC
    lw $t2, 0x18($sp)
    lui $v1, %hi(gfx_next)
    lh $t3, 0x1C($t2)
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

# @routine 8005B9F8 FanScreenDrawSums
# WHAT IT DOES: Draws the prizes still to be paid out and the money, as far as they
#   are shown yet.
# HOW: One under the other; without a perfect prize its line closes up.
# Entry: the object. Exit: nothing.
.section .text.FanScreenDrawSums, "ax", @progbits
.globl FanScreenDrawSums
FanScreenDrawSums:
    addiu $sp, $sp, -0x70
    li $t6, -0x47
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x70($sp)
    sw $t6, 0x68($sp)
    lh $v0, 0x20($a0)
    move $t7, $a0
    bltz $v0, 4f
     li $s1, 0x20
    lui $a1, %hi(D_800E137C)
    lh $a2, 0x22($t7)
    addiu $a1, $a1, %lo(D_800E137C)
    jal sprintf
     addiu $a0, $sp, 0x40
    lui $s3, %hi(loaded_blocks)
    addiu $s3, $s3, %lo(loaded_blocks)
    addiu $s0, $sp, 0x40
    li $s4, 0x20
1:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 3f
     nop
    beq $s4, $v0, 2f
     nop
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
    li $a1, -0x47
    jal SpriteDraw
     move $a2, $v0
2:
    addiu $s1, $s1, 0x8
    b 1b
     addiu $s0, $s0, 0x1
3:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t0, $a0, 16
    move $a0, $t0
    li $a1, -0x47
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $t2, 0x70($sp)
    li $t1, -0x27
    sw $t1, 0x68($sp)
    lh $v0, 0x20($t2)
    nop
4:
    lui $s3, %hi(loaded_blocks)
    addiu $s3, $s3, %lo(loaded_blocks)
    blez $v0, 8f
     li $s4, 0x20
    lw $t3, 0x70($sp)
    lui $a1, %hi(D_800E1380)
    lh $a2, 0x28($t3)
    move $s1, $s4
    addiu $a1, $a1, %lo(D_800E1380)
    addiu $a0, $sp, 0x40
    jal sprintf
     move $v1, $zero
    lh $s2, 0x6A($sp)
    addiu $s0, $sp, 0x40
5:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 7f
     nop
    beq $s4, $v0, 6f
     nop
    lh $a0, 0x3E($s3)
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
    jal SpriteDraw
     move $a2, $v0
6:
    addiu $s1, $s1, 0x8
    b 5b
     addiu $s0, $s0, 0x1
7:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t8, $a1, 16
    sra $t7, $a0, 16
    move $a0, $t7
    move $a1, $t8
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $t9, 0x68($sp)
    lw $t1, 0x70($sp)
    addiu $t0, $t9, 0x20
    sw $t0, 0x68($sp)
    lh $v0, 0x20($t1)
    nop
8:
    slti $at, $v0, 0x2
    bne $at, $zero, 13f
     slti $at, $v0, 0x3
    lw $t2, 0x70($sp)
    move $s1, $s4
    lh $t3, 0x2A($t2)
    addiu $a0, $sp, 0x40
    beq $t3, $zero, 12f
     lui $a1, %hi(D_800E1384)
    lh $a2, 0x24($t2)
    addiu $a1, $a1, %lo(D_800E1384)
    jal sprintf
     move $v1, $zero
    lh $s2, 0x6A($sp)
    addiu $s0, $sp, 0x40
9:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 11f
     nop
    beq $s4, $v0, 10f
     nop
    lh $a0, 0x3E($s3)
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
    jal SpriteDraw
     move $a2, $v0
10:
    addiu $s1, $s1, 0x8
    b 9b
     addiu $s0, $s0, 0x1
11:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t8, $a1, 16
    sra $t7, $a0, 16
    move $a0, $t7
    move $a1, $t8
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $t9, 0x68($sp)
    lw $t1, 0x70($sp)
    addiu $t0, $t9, 0x20
    sw $t0, 0x68($sp)
    lh $v0, 0x20($t1)
    nop
12:
    slti $at, $v0, 0x3
13:
    bne $at, $zero, 17f
     slti $at, $v0, 0x4
    lw $t3, 0x70($sp)
    lui $a1, %hi(D_800E1388)
    lh $a2, 0x26($t3)
    move $s1, $s4
    addiu $a1, $a1, %lo(D_800E1388)
    addiu $a0, $sp, 0x40
    jal sprintf
     move $v1, $zero
    lh $s2, 0x6A($sp)
    addiu $s0, $sp, 0x40
14:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 16f
     nop
    beq $s4, $v0, 15f
     nop
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t5, $a3, 0xFFFF
    sra $t4, $a1, 16
    sra $t2, $a0, 16
    move $a0, $t2
    move $a1, $t4
    move $a3, $t5
    jal SpriteDraw
     move $a2, $v0
15:
    addiu $s1, $s1, 0x8
    b 14b
     addiu $s0, $s0, 0x1
16:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t7, $a1, 16
    sra $t6, $a0, 16
    move $a0, $t6
    move $a1, $t7
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $t8, 0x68($sp)
    lw $t0, 0x70($sp)
    addiu $t9, $t8, 0x20
    sw $t9, 0x68($sp)
    lh $v0, 0x20($t0)
    nop
    slti $at, $v0, 0x4
17:
    bne $at, $zero, 21f
     lui $a2, %hi(riders+0xC)
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E138C)
    li $s1, 0x18
    addiu $a1, $a1, %lo(D_800E138C)
    addiu $a0, $sp, 0x40
    jal sprintf
     move $v1, $zero
    lh $s2, 0x6A($sp)
    addiu $s0, $sp, 0x40
18:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 20f
     nop
    beq $s4, $v0, 19f
     nop
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t2, $a3, 0xFFFF
    sra $t3, $a1, 16
    sra $t1, $a0, 16
    move $a0, $t1
    move $a1, $t3
    move $a3, $t2
    jal SpriteDraw
     move $a2, $v0
19:
    addiu $s1, $s1, 0x8
    b 18b
     addiu $s0, $s0, 0x1
20:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t5, $a1, 16
    sra $t4, $a0, 16
    move $a0, $t4
    move $a1, $t5
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
21:
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8005BE68 FanScreenDrawBest
# WHAT IT DOES: Draws the course's five best times with rider and board.
# HOW: The new one, if it is among them, blinks in a colour of its own; the first
#   three have another than the rest.
# Entry: the object. Exit: nothing.
.section .text.FanScreenDrawBest, "ax", @progbits
.globl FanScreenDrawBest
FanScreenDrawBest:
    addiu $sp, $sp, -0x40
    sw $fp, 0x38($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s7, 0x34($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(save_records)
    lui $s6, %hi(course)
    lui $fp, %hi(frames_built)
    move $s7, $a0
    sw $ra, 0x3C($sp)
    sw $s1, 0x1C($sp)
    li $s2, -0x50
    addiu $fp, $fp, %lo(frames_built)
    addiu $s6, $s6, %lo(course)
    addiu $s5, $s5, %lo(save_records)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s3, $zero
1:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    sll $s1, $s2, 16
    sra $t6, $s1, 16
    sll $a1, $t6, 16
    addiu $a3, $s0, 0x77
    andi $t8, $a3, 0xFFFF
    sra $t7, $a1, 16
    move $a1, $t7
    move $a3, $t8
    move $s1, $t6
    li $a0, -0x8
    jal SpriteDraw
     move $a2, $v0
    lhu $t9, 0x10($s7)
    slti $at, $s0, 0x3
    bne $s0, $t9, 2f
     li $a1, 0x10
    lh $t0, 0x0($fp)
    nop
    andi $t1, $t0, 0x1
    beq $t1, $zero, 2f
     nop
    b 3f
     li $a3, 0x10
2:
    beq $at, $zero, 3f
     li $a3, 0xD
    b 3f
     li $a3, 0xC
3:
    lh $t2, 0x0($s6)
    move $a2, $s2
    sll $t3, $t2, 2
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    addu $t4, $s5, $t3
    addu $a0, $t4, $s3
    jal LapScreenDrawTime
     addiu $a0, $a0, 0x156
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lh $t6, 0x0($s6)
    sll $a1, $s1, 16
    sll $t7, $t6, 2
    addu $t7, $t7, $t6
    addu $t8, $s5, $t7
    addu $t9, $t8, $s0
    lbu $a3, 0x78A0($t9)
    sra $t5, $a1, 16
    andi $t0, $a3, 0x7
    addiu $a3, $t0, 0x51
    andi $t1, $a3, 0xFFFF
    move $a3, $t1
    move $a1, $t5
    li $a0, 0x58
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lh $t3, 0x0($s6)
    sll $a1, $s1, 16
    sll $t4, $t3, 2
    addu $t4, $t4, $t3
    addu $t5, $s5, $t4
    addu $t6, $t5, $s0
    lbu $a3, 0x78A0($t6)
    sra $t2, $a1, 16
    sra $t7, $a3, 3
    addiu $a3, $t7, 0x7C
    andi $t8, $a3, 0xFFFF
    move $a3, $t8
    move $a1, $t2
    li $a0, 0x6C
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    li $at, 0x5
    addiu $s3, $s3, 0x4
    bne $s0, $at, 1b
     addiu $s2, $s2, 0x20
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

# @routine 8005C03C FanScreenDrawTimeHeading
# WHAT IT DOES: Draws the heading of the time.
# HOW: Through the fade while the screen fades in.
# Entry: the object. Exit: nothing.
.section .text.FanScreenDrawTimeHeading, "ax", @progbits
.globl FanScreenDrawTimeHeading
FanScreenDrawTimeHeading:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t7, 0x1C($a0)
    li $at, 0xFF
    beq $t7, $at, 1f
     li $a0, -0x70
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
    lh $t9, 0x1C($t8)
    nop
    andi $t0, $t9, 0xFF
    or $t1, $t0, $at
    sw $t1, 0x4($v0)
1:
    lui $a2, %hi(D_800E1390)
    addiu $a2, $a2, %lo(D_800E1390)
    li $a1, -0x40
    jal SmallLettersWrite
     li $a3, 0x5
    lw $t2, 0x18($sp)
    lui $v1, %hi(gfx_next)
    lh $t3, 0x1C($t2)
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

# @routine 8005C14C FanScreenDrawHeadings
# WHAT IT DOES: Draws the target, how much faster the lap was, and the headings of
#   the sums.
# HOW: When the time ran out "Time Out" stands in place of the first two. Without
#   a perfect prize its line closes up.
# Entry: the object. Exit: nothing.
.section .text.FanScreenDrawHeadings, "ax", @progbits
.globl FanScreenDrawHeadings
FanScreenDrawHeadings:
    addiu $sp, $sp, -0x70
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $t6, 0x1C($a0)
    li $at, 0xFF
    beq $t6, $at, 1f
     move $s2, $a0
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $v0, 0x0($s1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($s1)
    lui $t0, 0xFC11                      # 0xFC119623
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s1)
    lui $t1, 0xFF2F                      # 0xFF2FFFFF
    ori $t1, $t1, 0xFFFF
    ori $t0, $t0, 0x9623
    sw $t0, 0x0($v0)
    sw $t1, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t3, 0xB900                      # 0xB900031D
    addiu $t2, $v0, 0x8
    sw $t2, 0x0($s1)
    lui $t4, 0x50                        # 0x00504240
    ori $t4, $t4, 0x4240
    ori $t3, $t3, 0x31D
    sw $t3, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t6, 0xFA00                      # 0xFA000000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s1)
    sw $t6, 0x0($v0)
    lh $t7, 0x1C($s2)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v0)
1:
    lui $t0, %hi(time_up)
    lbu $t0, %lo(time_up)($t0)
    lui $s1, %hi(gfx_next)
    bne $t0, $zero, 2f
     addiu $s1, $s1, %lo(gfx_next)
    lui $a2, %hi(D_800E139C)
    addiu $a2, $a2, %lo(D_800E139C)
    li $a0, -0x68
    li $a1, -0x1F
    jal SmallLettersWrite
     li $a3, 0x7
    lui $t1, %hi(course)
    lh $t1, %lo(course)($t1)
    lui $t3, %hi(speed_game_targets)
    addiu $t3, $t3, %lo(speed_game_targets)
    sll $t2, $t1, 2
    addu $v0, $t2, $t3
    lh $t4, 0x2($v0)
    addiu $s0, $sp, 0x4C
    lb $a2, 0x0($v0)
    lb $a3, 0x1($v0)
    lui $a1, %hi(D_800E13A8)
    sra $t5, $t4, 8
    sw $t5, 0x10($sp)
    addiu $a1, $a1, %lo(D_800E13A8)
    jal sprintf
     move $a0, $s0
    li $a0, -0x68
    li $a1, -0x16
    move $a2, $s0
    jal SmallLettersWrite
     li $a3, 0x7
    lui $a2, %hi(D_800E13BC)
    addiu $a2, $a2, %lo(D_800E13BC)
    li $a0, -0x68
    li $a1, -0x8
    jal SmallLettersWrite
     li $a3, 0x7
    lh $t6, 0x1A($s2)
    lui $a1, %hi(D_800E13C4)
    lb $a2, 0x18($s2)
    lb $a3, 0x19($s2)
    sra $t7, $t6, 8
    sw $t7, 0x10($sp)
    addiu $a1, $a1, %lo(D_800E13C4)
    jal sprintf
     move $a0, $s0
    li $a0, -0x6C
    li $a1, 0x1
    move $a2, $s0
    jal SmallLettersWrite
     li $a3, 0x7
    b 3f
     nop
2:
    lui $a2, %hi(D_800E13D8)
    addiu $a2, $a2, %lo(D_800E13D8)
    li $a0, -0x68
    li $a1, -0x24
    jal SmallLettersWrite
     li $a3, 0x4
3:
    lui $a2, %hi(D_800E13E4)
    addiu $a2, $a2, %lo(D_800E13E4)
    li $a0, -0x8
    li $a1, -0x50
    jal SmallLettersWrite
     li $a3, 0x5
    li $s0, -0x30
    sll $a1, $s0, 16
    sra $t8, $a1, 16
    lui $a2, %hi(D_800E13F4)
    addiu $a2, $a2, %lo(D_800E13F4)
    move $a1, $t8
    li $a0, -0xC
    jal SmallLettersWrite
     li $a3, 0x5
    lh $t9, 0x2A($s2)
    addiu $s0, $s0, 0x20
    beq $t9, $zero, 4f
     li $a0, -0xC
    sll $a1, $s0, 16
    sra $t0, $a1, 16
    lui $a2, %hi(D_800E1408)
    addiu $a2, $a2, %lo(D_800E1408)
    move $a1, $t0
    jal SmallLettersWrite
     li $a3, 0x5
    addiu $s0, $s0, 0x20
4:
    sll $a1, $s0, 16
    sra $t1, $a1, 16
    lui $a2, %hi(D_800E1418)
    addiu $a2, $a2, %lo(D_800E1418)
    move $a1, $t1
    li $a0, -0x8
    jal SmallLettersWrite
     li $a3, 0x5
    addiu $s0, $s0, 0x20
    sll $a1, $s0, 16
    sra $t2, $a1, 16
    lui $a2, %hi(D_800E142C)
    addiu $a2, $a2, %lo(D_800E142C)
    move $a1, $t2
    li $a0, -0xC
    jal SmallLettersWrite
     li $a3, 0x5
    lh $t3, 0x1C($s2)
    li $at, 0xFF
    beq $t3, $at, 5f
     lui $t5, 0x600                       # 0x06000000
    lw $v0, 0x0($s1)
    lui $t6, %hi(flat_dl)
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s1)
    addiu $t6, $t6, %lo(flat_dl)
    sw $t6, 0x4($v0)
    sw $t5, 0x0($v0)
5:
    lw $ra, 0x2C($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8005C3E4 FanScreenBestEnd
# WHAT IT DOES: Shows the five best until the race is taken down.
# HOW: Only draws.
# Entry: the object. Exit: nothing.
.section .text.FanScreenBestEnd, "ax", @progbits
.globl FanScreenBestEnd
FanScreenBestEnd:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawBest)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(FanScreenDrawBest)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005C448 FanScreenBestAwaitButton
# WHAT IT DOES: Shows the five best until the player presses A.
# HOW: Then sets the flag that ends the results.
# Entry: the object. Exit: nothing.
.section .text.FanScreenBestAwaitButton, "ax", @progbits
.globl FanScreenBestAwaitButton
FanScreenBestAwaitButton:
    lui $t6, %hi(buttons_pressed)
    lw $t6, %lo(buttons_pressed)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x8000
    sw $ra, 0x14($sp)
    beq $t7, $zero, 1f
     sw $a0, 0x18($sp)
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t8, 0x0($v0)
    lw $a0, 0x18($sp)
    lui $a1, %hi(FanScreenBestEnd)
    ori $t9, $t8, 0x10
    sw $t9, 0x0($v0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FanScreenBestEnd)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawBest)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(FanScreenDrawBest)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005C4EC FanScreenSumsEnd
# WHAT IT DOES: Shows the sums until the race is taken down.
# HOW: Only draws.
# Entry: the object. Exit: nothing.
.section .text.FanScreenSumsEnd, "ax", @progbits
.globl FanScreenSumsEnd
FanScreenSumsEnd:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005C568 FanScreenSumsAwaitButton
# WHAT IT DOES: Shows the finished sums until the player presses A.
# HOW: With a new record the five best come next, and end the results; without one
#   the results end here.
# Entry: the object. Exit: nothing.
.section .text.FanScreenSumsAwaitButton, "ax", @progbits
.globl FanScreenSumsAwaitButton
FanScreenSumsAwaitButton:
    lui $t6, %hi(buttons_pressed)
    lw $t6, %lo(buttons_pressed)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    andi $t7, $t6, 0x8000
    move $s0, $a0
    beq $t7, $zero, 2f
     sw $ra, 0x1C($sp)
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lhu $t8, 0x10($s0)
    lui $v0, %hi(scene_signal)
    slti $at, $t8, 0x5
    beq $at, $zero, 1f
     addiu $v0, $v0, %lo(scene_signal)
    lui $a1, %hi(FanScreenBestAwaitButton)
    addiu $a1, $a1, %lo(FanScreenBestAwaitButton)
    jal ObjectSetUpdate
     move $a0, $s0
    b 2f
     nop
1:
    lw $t9, 0x0($v0)
    lui $a1, %hi(FanScreenSumsEnd)
    ori $t0, $t9, 0x10
    sw $t0, 0x0($v0)
    addiu $a1, $a1, %lo(FanScreenSumsEnd)
    jal ObjectSetUpdate
     move $a0, $s0
2:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005C64C FanScreenPay
# WHAT IT DOES: Pays the prizes out into the player's money.
# HOW: 8 of each a frame, or all at once while A is down. The money stops at
#   999999. A sound every third frame, another at the end.
# Entry: the object. Exit: nothing.
.section .text.FanScreenPay, "ax", @progbits
.globl FanScreenPay
FanScreenPay:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x1E($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     li $t6, 0x2
    sh $t6, 0x1E($a0)
    li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    b 2f
     lh $v0, 0x22($s0)
1:
    addiu $t7, $v0, -0x1
    sh $t7, 0x1E($s0)
    lh $v0, 0x22($s0)
2:
    lui $a0, %hi(riders)
    slti $at, $v0, 0x8
    bne $at, $zero, 3f
     addiu $a0, $a0, %lo(riders)
    lui $a1, %hi(buttons_pressed)
    addiu $a1, $a1, %lo(buttons_pressed)
    lw $t8, 0x0($a1)
    nop
    andi $t9, $t8, 0x8000
    bne $t9, $zero, 3f
     nop
    li $v0, 0x8
3:
    lw $t0, 0xC($a0)
    lui $a1, %hi(buttons_pressed)
    addu $t1, $t0, $v0
    sw $t1, 0xC($a0)
    lh $t2, 0x22($s0)
    addiu $a1, $a1, %lo(buttons_pressed)
    subu $t3, $t2, $v0
    lh $v0, 0x28($s0)
    sh $t3, 0x22($s0)
    slti $at, $v0, 0x8
    bne $at, $zero, 4f
     nop
    lw $t4, 0x0($a1)
    nop
    andi $t5, $t4, 0x8000
    bne $t5, $zero, 4f
     nop
    li $v0, 0x8
4:
    lw $t6, 0xC($a0)
    nop
    addu $t7, $t6, $v0
    sw $t7, 0xC($a0)
    lh $t8, 0x28($s0)
    nop
    subu $t9, $t8, $v0
    lh $v0, 0x24($s0)
    sh $t9, 0x28($s0)
    slti $at, $v0, 0x8
    bne $at, $zero, 5f
     nop
    lw $t0, 0x0($a1)
    nop
    andi $t1, $t0, 0x8000
    bne $t1, $zero, 5f
     nop
    li $v0, 0x8
5:
    lw $t2, 0xC($a0)
    nop
    addu $t3, $t2, $v0
    sw $t3, 0xC($a0)
    lh $t4, 0x24($s0)
    lui $t3, 0xF                         # 0x000F423F
    subu $t5, $t4, $v0
    lh $v0, 0x26($s0)
    sh $t5, 0x24($s0)
    slti $at, $v0, 0x8
    bne $at, $zero, 6f
     ori $t3, $t3, 0x423F
    lw $t6, 0x0($a1)
    nop
    andi $t7, $t6, 0x8000
    bne $t7, $zero, 6f
     nop
    li $v0, 0x8
6:
    lw $t8, 0xC($a0)
    lui $at, 0xF                         # 0x000F4240
    addu $t9, $t8, $v0
    sw $t9, 0xC($a0)
    lh $t0, 0x26($s0)
    ori $at, $at, 0x4240
    subu $t1, $t0, $v0
    sh $t1, 0x26($s0)
    lw $t2, 0xC($a0)
    nop
    slt $at, $t2, $at
    bne $at, $zero, 7f
     nop
    sw $t3, 0xC($a0)
7:
    lh $t4, 0x28($s0)
    nop
    bne $t4, $zero, 8f
     nop
    lh $t5, 0x22($s0)
    nop
    bne $t5, $zero, 8f
     nop
    lh $t6, 0x24($s0)
    nop
    bne $t6, $zero, 8f
     nop
    lh $t7, 0x26($s0)
    li $a0, 0x2
    bne $t7, $zero, 8f
     nop
    jal SoundPlay
     li $a1, 0x32
    li $t8, 0x14
    lui $a1, %hi(FanScreenSumsAwaitButton)
    sh $t8, 0x1E($s0)
    addiu $a1, $a1, %lo(FanScreenSumsAwaitButton)
    jal ObjectSetUpdate
     move $a0, $s0
8:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005C89C FanScreenShowAll
# WHAT IT DOES: Shows all sums a little longer before they are paid out.
# HOW: Waits for the timer, then the next step.
# Entry: the object. Exit: nothing.
.section .text.FanScreenShowAll, "ax", @progbits
.globl FanScreenShowAll
FanScreenShowAll:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1E($a0)
    li $t6, 0x4
    addiu $t8, $t7, -0x1
    sh $t8, 0x1E($a0)
    lh $t9, 0x1E($a0)
    move $s0, $a0
    bne $t9, $zero, 1f
     sh $t6, 0x20($a0)
    lui $a1, %hi(FanScreenPay)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FanScreenPay)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005C944 FanScreenShowMoney
# WHAT IT DOES: Shows all sums, the money among them.
# HOW: Waits for the timer, then the next step.
# Entry: the object. Exit: nothing.
.section .text.FanScreenShowMoney, "ax", @progbits
.globl FanScreenShowMoney
FanScreenShowMoney:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1E($a0)
    li $t6, 0x4
    addiu $t8, $t7, -0x1
    sh $t8, 0x1E($a0)
    lh $t9, 0x1E($a0)
    move $s0, $a0
    bne $t9, $zero, 1f
     sh $t6, 0x20($a0)
    li $t0, 0xA
    lui $a1, %hi(FanScreenShowAll)
    sh $t0, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FanScreenShowAll)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005C9F4 FanScreenShowComplete
# WHAT IT DOES: Shows the prizes down to the one for finishing.
# HOW: Waits for the timer, then a sound and the next one.
# Entry: the object. Exit: nothing.
.section .text.FanScreenShowComplete, "ax", @progbits
.globl FanScreenShowComplete
FanScreenShowComplete:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1E($a0)
    li $t6, 0x3
    addiu $t8, $t7, -0x1
    sh $t8, 0x1E($a0)
    lh $t9, 0x1E($a0)
    move $s0, $a0
    bne $t9, $zero, 1f
     sh $t6, 0x20($a0)
    li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    li $t0, 0x14
    lui $a1, %hi(FanScreenShowMoney)
    sh $t0, 0x1E($s0)
    addiu $a1, $a1, %lo(FanScreenShowMoney)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005CAB4 FanScreenShowPerfect
# WHAT IT DOES: Shows the prizes down to the perfect one.
# HOW: Waits for the timer, then a sound and the next one.
# Entry: the object. Exit: nothing.
.section .text.FanScreenShowPerfect, "ax", @progbits
.globl FanScreenShowPerfect
FanScreenShowPerfect:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1E($a0)
    li $t6, 0x2
    addiu $t8, $t7, -0x1
    sh $t8, 0x1E($a0)
    lh $t9, 0x1E($a0)
    move $s0, $a0
    bne $t9, $zero, 1f
     sh $t6, 0x20($a0)
    li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    li $t0, 0x14
    lui $a1, %hi(FanScreenShowComplete)
    sh $t0, 0x1E($s0)
    addiu $a1, $a1, %lo(FanScreenShowComplete)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005CB74 FanScreenShowFanPrize
# WHAT IT DOES: Shows the prizes for time and fans.
# HOW: Waits for the timer, then a sound and the next one; the perfect prize is
#   passed over when it was not won.
# Entry: the object. Exit: nothing.
.section .text.FanScreenShowFanPrize, "ax", @progbits
.globl FanScreenShowFanPrize
FanScreenShowFanPrize:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1E($a0)
    li $t6, 0x1
    addiu $t8, $t7, -0x1
    sh $t8, 0x1E($a0)
    lh $t9, 0x1E($a0)
    move $s0, $a0
    bne $t9, $zero, 2f
     sh $t6, 0x20($a0)
    li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    lh $t1, 0x2A($s0)
    li $t0, 0x14
    beq $t1, $zero, 1f
     sh $t0, 0x1E($s0)
    lui $a1, %hi(FanScreenShowPerfect)
    addiu $a1, $a1, %lo(FanScreenShowPerfect)
    jal ObjectSetUpdate
     move $a0, $s0
    b 2f
     nop
1:
    lui $a1, %hi(FanScreenShowComplete)
    addiu $a1, $a1, %lo(FanScreenShowComplete)
    jal ObjectSetUpdate
     move $a0, $s0
2:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005CC54 FanScreenShowTimePrize
# WHAT IT DOES: Shows the prize for the time.
# HOW: Waits for the timer, then a sound and the next one.
# Entry: the object. Exit: nothing.
.section .text.FanScreenShowTimePrize, "ax", @progbits
.globl FanScreenShowTimePrize
FanScreenShowTimePrize:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1E($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1E($a0)
    lh $t8, 0x1E($a0)
    sh $zero, 0x20($a0)
    bne $t8, $zero, 1f
     li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    li $t9, 0x14
    lui $a1, %hi(FanScreenShowFanPrize)
    sh $t9, 0x1E($s0)
    addiu $a1, $a1, %lo(FanScreenShowFanPrize)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawSums)
    addiu $a1, $a1, %lo(FanScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005CD10 FanScreenShowTime
# WHAT IT DOES: Shows time and headings, then the first prize too.
# HOW: 20 frames, and a sound for the change.
# Entry: the object. Exit: nothing.
.section .text.FanScreenShowTime, "ax", @progbits
.globl FanScreenShowTime
FanScreenShowTime:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1E($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1E($a0)
    lh $t8, 0x1E($a0)
    li $t9, 0x14
    bne $t8, $zero, 1f
     li $a1, 0x32
    sh $t9, 0x1E($a0)
    jal SoundPlay
     li $a0, 0x1A
    lui $a1, %hi(FanScreenShowTimePrize)
    addiu $a1, $a1, %lo(FanScreenShowTimePrize)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005CDB0 FanScreenFadeIn
# WHAT IT DOES: Fades time and headings in.
# HOW: 16 steps.
# Entry: the object. Exit: nothing.
.section .text.FanScreenFadeIn, "ax", @progbits
.globl FanScreenFadeIn
FanScreenFadeIn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1C($a0)
    move $s0, $a0
    addiu $t7, $t6, 0x10
    sh $t7, 0x1C($a0)
    lh $t8, 0x1C($a0)
    li $t9, 0x14
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     li $t0, 0xFF
    lui $a1, %hi(FanScreenShowTime)
    sh $t9, 0x1E($a0)
    sh $t0, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FanScreenShowTime)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(FanScreenDrawTime)
    addiu $a1, $a1, %lo(FanScreenDrawTime)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawTimeHeading)
    addiu $a1, $a1, %lo(FanScreenDrawTimeHeading)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(FanScreenDrawHeadings)
    addiu $a1, $a1, %lo(FanScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005CE4C FanScreenInit
# WHAT IT DOES: Sets up the screen and works out the prizes.
# HOW: 300 for finishing, 100 on course 9; 20 for each second under the target and
#   300 more for all fans, neither when the time ran out; 10 a fan.
# Entry: the object. Exit: nothing.
.section .text.FanScreenInit, "ax", @progbits
.globl FanScreenInit
FanScreenInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x12C
    sh $zero, 0x1C($a0)
    sh $zero, 0x2A($a0)
    sh $zero, 0x24($a0)
    sh $t6, 0x26($a0)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    li $at, 0x9
    bne $v0, $at, 1f
     move $a3, $a0
    li $t7, 0x64
    sh $t7, 0x26($a0)
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    nop
1:
    lui $t9, %hi(speed_game_targets)
    addiu $t9, $t9, %lo(speed_game_targets)
    sll $t8, $v0, 2
    lui $a1, %hi(clock_up)
    addiu $a1, $a1, %lo(clock_up)
    addu $a0, $t8, $t9
    addiu $a2, $a3, 0x18
    jal TimeCompare
     sw $a3, 0x18($sp)
    lui $t0, %hi(time_up)
    lbu $t0, %lo(time_up)($t0)
    lw $a3, 0x18($sp)
    beq $t0, $zero, 2f
     lui $a1, %hi(FanScreenFadeIn)
    sh $zero, 0x22($a3)
    lui $v0, %hi(riders+0x570)
    lh $v0, %lo(riders+0x570)($v0)
    b 4f
     sll $t9, $v0, 2
2:
    lb $t1, 0x18($a3)
    lb $t3, 0x19($a3)
    sll $t2, $t1, 4
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addu $t4, $t2, $t3
    sll $t5, $t4, 2
    addu $t5, $t5, $t4
    lui $v1, %hi(riders)
    sll $t5, $t5, 2
    addiu $v1, $v1, %lo(riders)
    sh $t5, 0x22($a3)
    lh $t6, 0x572($v1)
    lh $v0, 0x570($v1)
    li $t7, 0x1
    bne $v0, $t6, 3f
     li $t8, 0x12C
    sh $t7, 0x2A($a3)
    sh $t8, 0x24($a3)
    lui $v0, %hi(riders+0x570)
    lh $v0, %lo(riders+0x570)($v0)
    nop
3:
    sll $t9, $v0, 2
4:
    addu $t9, $t9, $v0
    sll $t9, $t9, 1
    sh $t9, 0x28($a3)
    move $a0, $a3
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(FanScreenFadeIn)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
