# The end of the trick course: the points and the tricks made, the prizes for
# them, and the course's five best scores. The prizes run into the player's
# money.

.set noreorder
.set noat
.set nomacro

# @routine 8005CF60 TrickScreenDrawPoints
# WHAT IT DOES: Draws the trick points and the number of tricks made.
# HOW: The start moves left by half a figure for each further one, so that they
#   stand in the middle.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenDrawPoints, "ax", @progbits
.globl TrickScreenDrawPoints
TrickScreenDrawPoints:
    addiu $sp, $sp, -0x88
    sw $ra, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $t6, 0x18($a0)
    li $at, 0xFF
    beq $t6, $at, 1f
     move $a3, $a0
    lui $s4, %hi(gfx_next)
    addiu $s4, $s4, %lo(gfx_next)
    lw $v0, 0x0($s4)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s4)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($s4)
    lui $t0, 0xFC11                      # 0xFC119623
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s4)
    lui $t1, 0xFF2F                      # 0xFF2FFFFF
    ori $t1, $t1, 0xFFFF
    ori $t0, $t0, 0x9623
    sw $t0, 0x0($v0)
    sw $t1, 0x4($v0)
    lw $v0, 0x0($s4)
    lui $t3, 0xB900                      # 0xB900031D
    addiu $t2, $v0, 0x8
    sw $t2, 0x0($s4)
    lui $t4, 0x50                        # 0x00504240
    ori $t4, $t4, 0x4240
    ori $t3, $t3, 0x31D
    sw $t3, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s4)
    lui $t6, 0xFA00                      # 0xFA000000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s4)
    sw $t6, 0x0($v0)
    lh $t7, 0x18($a3)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v0)
1:
    lui $a2, %hi(riders+0x2C0)
    lui $s4, %hi(gfx_next)
    lh $a2, %lo(riders+0x2C0)($a2)
    lui $a1, %hi(D_800E143C)
    addiu $s4, $s4, %lo(gfx_next)
    addiu $a1, $a1, %lo(D_800E143C)
    addiu $a0, $sp, 0x5C
    jal sprintf
     sw $a3, 0x88($sp)
    lui $v1, %hi(riders+0x2C0)
    lh $v1, %lo(riders+0x2C0)($v1)
    li $s1, -0x50
    slti $at, $v1, 0xA
    bne $at, $zero, 2f
     addiu $s0, $sp, 0x5C
    li $s1, -0x54
2:
    slti $at, $v1, 0x64
    bne $at, $zero, 3f
     lui $s3, %hi(loaded_blocks)
    li $s1, -0x58
3:
    slti $at, $v1, 0x3E8
    bne $at, $zero, 4f
     addiu $s3, $s3, %lo(loaded_blocks)
    li $s1, -0x5C
4:
    li $s2, 0x20
5:
    lbu $v0, 0x0($s0)
    nop
    bne $v0, $zero, 6f
     nop
    b 8f
     li $s1, -0x50
6:
    beq $s2, $v0, 7f
     nop
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t1, $a3, 0xFFFF
    sra $t0, $a0, 16
    move $a0, $t0
    move $a3, $t1
    li $a1, -0x37
    jal SpriteDraw
     move $a2, $v0
7:
    addiu $s0, $s0, 0x1
    b 5b
     addiu $s1, $s1, 0x8
8:
    lui $a2, %hi(riders+0x2C3)
    lb $a2, %lo(riders+0x2C3)($a2)
    lui $a1, %hi(D_800E1440)
    addiu $a1, $a1, %lo(D_800E1440)
    jal sprintf
     addiu $a0, $sp, 0x5C
    lui $t2, %hi(riders+0x2C3)
    lb $t2, %lo(riders+0x2C3)($t2)
    addiu $s0, $sp, 0x5C
    slti $at, $t2, 0xA
    bne $at, $zero, 9f
     nop
    li $s1, -0x54
9:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 11f
     lw $t6, 0x88($sp)
    beq $s2, $v0, 10f
     nop
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t4, $a3, 0xFFFF
    sra $t3, $a0, 16
    li $t5, 0xE
    sw $t5, 0x10($sp)
    move $a0, $t3
    move $a3, $t4
    li $a1, -0x13
    jal SpriteDrawRecoloured
     move $a2, $v0
10:
    addiu $s0, $s0, 0x1
    b 9b
     addiu $s1, $s1, 0x8
    lw $t6, 0x88($sp)
11:
    li $at, 0xFF
    lh $t7, 0x18($t6)
    nop
    beq $t7, $at, 12f
     lw $ra, 0x34($sp)
    lw $v0, 0x0($s4)
    lui $t0, %hi(flat_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s4)
    addiu $t0, $t0, %lo(flat_dl)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t0, 0x4($v0)
    lw $ra, 0x34($sp)
12:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8005D1CC TrickScreenDrawSums
# WHAT IT DOES: Draws the prizes still to be paid out and the money, as far as they
#   are shown yet.
# HOW: One under the other.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenDrawSums, "ax", @progbits
.globl TrickScreenDrawSums
TrickScreenDrawSums:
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
    lh $v0, 0x1C($a0)
    move $t7, $a0
    bltz $v0, 4f
     li $s1, 0x20
    lui $a1, %hi(D_800E1444)
    lh $a2, 0x1E($t7)
    addiu $a1, $a1, %lo(D_800E1444)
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
    li $t1, -0x1F
    sw $t1, 0x68($sp)
    lh $v0, 0x1C($t2)
    nop
4:
    lui $s3, %hi(loaded_blocks)
    addiu $s3, $s3, %lo(loaded_blocks)
    blez $v0, 8f
     li $s4, 0x20
    lw $t3, 0x70($sp)
    lui $a1, %hi(D_800E1448)
    lh $a2, 0x20($t3)
    move $s1, $s4
    addiu $a1, $a1, %lo(D_800E1448)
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
    addiu $t0, $t9, 0x28
    sw $t0, 0x68($sp)
    lh $v0, 0x1C($t1)
    nop
8:
    slti $at, $v0, 0x2
    bne $at, $zero, 12f
     slti $at, $v0, 0x3
    lw $t2, 0x70($sp)
    lui $a1, %hi(D_800E144C)
    lh $a2, 0x22($t2)
    move $s1, $s4
    addiu $a1, $a1, %lo(D_800E144C)
    addiu $a0, $sp, 0x40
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
    andi $t5, $a3, 0xFFFF
    sra $t4, $a1, 16
    sra $t3, $a0, 16
    move $a0, $t3
    move $a1, $t4
    move $a3, $t5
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
    sra $t7, $a1, 16
    sra $t6, $a0, 16
    move $a0, $t6
    move $a1, $t7
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $t8, 0x68($sp)
    lw $t0, 0x70($sp)
    addiu $t9, $t8, 0x28
    sw $t9, 0x68($sp)
    lh $v0, 0x1C($t0)
    nop
    slti $at, $v0, 0x3
12:
    bne $at, $zero, 16f
     lui $a2, %hi(riders+0xC)
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E1450)
    li $s1, 0x18
    addiu $a1, $a1, %lo(D_800E1450)
    addiu $a0, $sp, 0x40
    jal sprintf
     move $v1, $zero
    lh $s2, 0x6A($sp)
    addiu $s0, $sp, 0x40
13:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 15f
     nop
    beq $s4, $v0, 14f
     nop
    lh $a0, 0x3E($s3)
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
    jal SpriteDraw
     move $a2, $v0
14:
    addiu $s1, $s1, 0x8
    b 13b
     addiu $s0, $s0, 0x1
15:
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
16:
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8005D558 TrickScreenDrawBest
# WHAT IT DOES: Draws the course's five best scores with rider and board.
# HOW: The new one, if it is among them, blinks in a colour of its own; the first
#   three have another than the rest.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenDrawBest, "ax", @progbits
.globl TrickScreenDrawBest
TrickScreenDrawBest:
    addiu $sp, $sp, -0x90
    sw $fp, 0x40($sp)
    sw $s4, 0x30($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s3, 0x2C($sp)
    lui $s4, %hi(loaded_blocks)
    lui $fp, %hi(save_records)
    sw $ra, 0x44($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    sw $a0, 0x90($sp)
    li $s6, -0x50
    addiu $fp, $fp, %lo(save_records)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s3, $zero
    li $s5, 0x20
    move $s7, $zero
1:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    sll $s2, $s6, 16
    sra $t6, $s2, 16
    sll $a1, $t6, 16
    addiu $a3, $s3, 0x77
    andi $t8, $a3, 0xFFFF
    sra $t7, $a1, 16
    move $a1, $t7
    move $a3, $t8
    move $s2, $t6
    li $a0, -0x8
    jal SpriteDraw
     move $a2, $v0
    lw $t9, 0x90($sp)
    lui $t1, %hi(frames_built)
    lhu $t0, 0x10($t9)
    addiu $a0, $sp, 0x5C
    bne $s3, $t0, 2f
     lui $t3, %hi(course)
    lh $t1, %lo(frames_built)($t1)
    nop
    andi $t2, $t1, 0x1
    beq $t2, $zero, 3f
     slti $at, $s3, 0x3
    b 4f
     li $s1, 0x10
2:
    slti $at, $s3, 0x3
3:
    beq $at, $zero, 4f
     li $s1, 0xD
    b 4f
     li $s1, 0xC
4:
    lh $t3, %lo(course)($t3)
    lui $a1, %hi(D_800E1454)
    sll $t4, $t3, 2
    addu $t4, $t4, $t3
    sll $t4, $t4, 1
    addu $t5, $fp, $t4
    addu $t6, $t5, $s7
    lhu $a2, 0x7756($t6)
    jal sprintf
     addiu $a1, $a1, %lo(D_800E1454)
    lbu $t7, 0x5C($sp)
    nop
    beq $s5, $t7, 5f
     lbu $t0, 0x5D($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x5C($sp)
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t9, $a3, 0xFFFF
    sra $t8, $a1, 16
    move $a1, $t8
    move $a3, $t9
    li $a0, 0x10
    move $a2, $v0
    jal SpriteDrawRecoloured
     sw $s1, 0x10($sp)
    lbu $t0, 0x5D($sp)
5:
    nop
    beq $s5, $t0, 6f
     lbu $t3, 0x5E($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     andi $s0, $s1, 0xFFFF
    lbu $a3, 0x5D($sp)
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t2, $a3, 0xFFFF
    sra $t1, $a1, 16
    move $a1, $t1
    move $a3, $t2
    li $a0, 0x18
    move $a2, $v0
    jal SpriteDrawRecoloured
     sw $s0, 0x10($sp)
    lbu $t3, 0x5E($sp)
6:
    nop
    beq $s5, $t3, 7f
     lbu $t7, 0x5F($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     andi $s0, $s1, 0xFFFF
    lbu $a3, 0x5E($sp)
    sll $a0, $s5, 16
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t6, $a3, 0xFFFF
    sra $t5, $a1, 16
    sra $t4, $a0, 16
    move $a0, $t4
    move $a1, $t5
    move $a3, $t6
    move $a2, $v0
    jal SpriteDrawRecoloured
     sw $s0, 0x10($sp)
    lbu $t7, 0x5F($sp)
7:
    nop
    beq $s5, $t7, 8f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     andi $s0, $s1, 0xFFFF
    lbu $a3, 0x5F($sp)
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t9, $a3, 0xFFFF
    sra $t8, $a1, 16
    move $a1, $t8
    move $a3, $t9
    li $a0, 0x28
    move $a2, $v0
    jal SpriteDrawRecoloured
     sw $s0, 0x10($sp)
8:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lui $t1, %hi(course)
    lh $t1, %lo(course)($t1)
    sll $a1, $s2, 16
    sll $t2, $t1, 2
    addu $t2, $t2, $t1
    addu $t3, $fp, $t2
    addu $t4, $t3, $s3
    lbu $a3, 0x77C4($t4)
    sra $t0, $a1, 16
    andi $t5, $a3, 0x7
    addiu $a3, $t5, 0x51
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    move $a1, $t0
    li $a0, 0x40
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    sll $a1, $s2, 16
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    addu $t0, $fp, $t9
    addu $t1, $t0, $s3
    lbu $a3, 0x77C4($t1)
    sra $t7, $a1, 16
    sra $t2, $a3, 3
    addiu $a3, $t2, 0x7C
    andi $t3, $a3, 0xFFFF
    move $a3, $t3
    move $a1, $t7
    li $a0, 0x54
    jal SpriteDraw
     move $a2, $v0
    addiu $s3, $s3, 0x1
    li $at, 0x5
    addiu $s7, $s7, 0x2
    bne $s3, $at, 1b
     addiu $s6, $s6, 0x20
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
     addiu $sp, $sp, 0x90

# @routine 8005D860 TrickScreenDrawPointHeadings
# WHAT IT DOES: Draws the headings of points and tricks, and "Time Out" when it was.
# HOW: Through the fade while the screen fades in.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenDrawPointHeadings, "ax", @progbits
.globl TrickScreenDrawPointHeadings
TrickScreenDrawPointHeadings:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t7, 0x18($a0)
    li $at, 0xFF
    beq $t7, $at, 1f
     li $a0, -0x68
    lui $t0, %hi(gfx_next)
    addiu $t0, $t0, %lo(gfx_next)
    lw $v0, 0x0($t0)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($t0)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($t0)
    lui $t2, 0xFC11                      # 0xFC119623
    addiu $t1, $v0, 0x8
    sw $t1, 0x0($t0)
    lui $t3, 0xFF2F                      # 0xFF2FFFFF
    ori $t3, $t3, 0xFFFF
    ori $t2, $t2, 0x9623
    sw $t2, 0x0($v0)
    sw $t3, 0x4($v0)
    lw $v0, 0x0($t0)
    lui $t5, 0xB900                      # 0xB900031D
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($t0)
    lui $t6, 0x50                        # 0x00504240
    ori $t6, $t6, 0x4240
    ori $t5, $t5, 0x31D
    sw $t5, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($t0)
    lui $t8, 0xFA00                      # 0xFA000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($t0)
    sw $t8, 0x0($v0)
    lw $t9, 0x18($sp)
    li $at, -0x100
    lh $t1, 0x18($t9)
    nop
    andi $t2, $t1, 0xFF
    or $t3, $t2, $at
    sw $t3, 0x4($v0)
1:
    lui $a2, %hi(D_800E1458)
    addiu $a2, $a2, %lo(D_800E1458)
    li $a1, -0x40
    jal SmallLettersWrite
     li $a3, 0x6
    lui $a2, %hi(D_800E1460)
    addiu $a2, $a2, %lo(D_800E1460)
    li $a0, -0x64
    li $a1, -0x1C
    jal SmallLettersWrite
     li $a3, 0x5
    lui $t4, %hi(time_up)
    lbu $t4, %lo(time_up)($t4)
    lui $t0, %hi(gfx_next)
    beq $t4, $zero, 2f
     addiu $t0, $t0, %lo(gfx_next)
    lui $a2, %hi(D_800E1468)
    addiu $a2, $a2, %lo(D_800E1468)
    li $a0, -0x6C
    li $a1, 0x8
    jal SmallLettersWrite
     li $a3, 0x4
    lui $t0, %hi(gfx_next)
    addiu $t0, $t0, %lo(gfx_next)
2:
    lw $t5, 0x18($sp)
    li $at, 0xFF
    lh $t6, 0x18($t5)
    lui $t8, 0x600                       # 0x06000000
    beq $t6, $at, 3f
     lui $t9, %hi(flat_dl)
    lw $v0, 0x0($t0)
    addiu $t9, $t9, %lo(flat_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($t0)
    sw $t9, 0x4($v0)
    sw $t8, 0x0($v0)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005D9B4 TrickScreenDrawHeadings
# WHAT IT DOES: Draws the headings of the sums.
# HOW: Through the fade while the screen fades in.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenDrawHeadings, "ax", @progbits
.globl TrickScreenDrawHeadings
TrickScreenDrawHeadings:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    sw $a0, 0x20($sp)
    lh $t7, 0x18($a0)
    li $at, 0xFF
    beq $t7, $at, 1f
     li $a0, -0xC
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    lw $v0, 0x0($s1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($s1)
    lui $t1, 0xFC11                      # 0xFC119623
    addiu $t0, $v0, 0x8
    sw $t0, 0x0($s1)
    lui $t2, 0xFF2F                      # 0xFF2FFFFF
    ori $t2, $t2, 0xFFFF
    ori $t1, $t1, 0x9623
    sw $t1, 0x0($v0)
    sw $t2, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t4, 0xB900                      # 0xB900031D
    addiu $t3, $v0, 0x8
    sw $t3, 0x0($s1)
    lui $t5, 0x50                        # 0x00504240
    ori $t5, $t5, 0x4240
    ori $t4, $t4, 0x31D
    sw $t4, 0x0($v0)
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t7, 0xFA00                      # 0xFA000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s1)
    sw $t7, 0x0($v0)
    lw $t8, 0x20($sp)
    li $at, -0x100
    lh $t9, 0x18($t8)
    nop
    andi $t0, $t9, 0xFF
    or $t1, $t0, $at
    sw $t1, 0x4($v0)
1:
    lui $s1, %hi(gfx_next)
    lui $a2, %hi(D_800E1474)
    addiu $s1, $s1, %lo(gfx_next)
    addiu $a2, $a2, %lo(D_800E1474)
    li $a1, -0x50
    jal SmallLettersWrite
     li $a3, 0x5
    li $s0, -0x28
    sll $a1, $s0, 16
    sra $t2, $a1, 16
    lui $a2, %hi(D_800E1484)
    addiu $a2, $a2, %lo(D_800E1484)
    move $a1, $t2
    li $a0, -0x8
    jal SmallLettersWrite
     li $a3, 0x5
    addiu $s0, $s0, 0x28
    sll $a1, $s0, 16
    sra $t3, $a1, 16
    lui $a2, %hi(D_800E1494)
    addiu $a2, $a2, %lo(D_800E1494)
    move $a1, $t3
    li $a0, -0x8
    jal SmallLettersWrite
     li $a3, 0x5
    addiu $s0, $s0, 0x28
    sll $a1, $s0, 16
    sra $t4, $a1, 16
    lui $a2, %hi(D_800E14A8)
    addiu $a2, $a2, %lo(D_800E14A8)
    move $a1, $t4
    li $a0, -0xC
    jal SmallLettersWrite
     li $a3, 0x5
    lw $t5, 0x20($sp)
    li $at, 0xFF
    lh $t6, 0x18($t5)
    lui $t8, 0x600                       # 0x06000000
    beq $t6, $at, 2f
     lui $t9, %hi(flat_dl)
    lw $v0, 0x0($s1)
    addiu $t9, $t9, %lo(flat_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s1)
    sw $t9, 0x4($v0)
    sw $t8, 0x0($v0)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005DB3C TrickScreenDrawUnits
# WHAT IT DOES: Draws "P" after each of the five best.
# HOW: The first three in one colour, the rest in another.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenDrawUnits, "ax", @progbits
.globl TrickScreenDrawUnits
TrickScreenDrawUnits:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lui $a2, %hi(D_800E14B8)
    addiu $a2, $a2, %lo(D_800E14B8)
    li $a0, 0x30
    li $a1, -0x48
    jal SmallLettersWrite
     li $a3, 0x6
    lui $a2, %hi(D_800E14BC)
    addiu $a2, $a2, %lo(D_800E14BC)
    li $a0, 0x30
    li $a1, -0x28
    jal SmallLettersWrite
     li $a3, 0x6
    lui $a2, %hi(D_800E14C0)
    addiu $a2, $a2, %lo(D_800E14C0)
    li $a0, 0x30
    li $a1, -0x8
    jal SmallLettersWrite
     li $a3, 0x6
    lui $a2, %hi(D_800E14C4)
    addiu $a2, $a2, %lo(D_800E14C4)
    li $a0, 0x30
    li $a1, 0x18
    jal SmallLettersWrite
     li $a3, 0x4
    lui $a2, %hi(D_800E14C8)
    addiu $a2, $a2, %lo(D_800E14C8)
    li $a0, 0x30
    li $a1, 0x38
    jal SmallLettersWrite
     li $a3, 0x4
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005DBD0 TrickScreenBestEnd
# WHAT IT DOES: Shows the five best until the race is taken down.
# HOW: Only draws.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenBestEnd, "ax", @progbits
.globl TrickScreenBestEnd
TrickScreenBestEnd:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawBest)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(TrickScreenDrawBest)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawUnits)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(TrickScreenDrawUnits)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005DC4C TrickScreenBestAwaitButton
# WHAT IT DOES: Shows the five best until the player presses A.
# HOW: Then sets the flag that ends the results.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenBestAwaitButton, "ax", @progbits
.globl TrickScreenBestAwaitButton
TrickScreenBestAwaitButton:
    lui $t6, %hi(buttons_pressed)
    lw $t6, %lo(buttons_pressed)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    andi $t7, $t6, 0x8000
    move $s0, $a0
    beq $t7, $zero, 1f
     sw $ra, 0x1C($sp)
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t8, 0x0($v0)
    lui $a1, %hi(TrickScreenBestEnd)
    ori $t9, $t8, 0x10
    sw $t9, 0x0($v0)
    addiu $a1, $a1, %lo(TrickScreenBestEnd)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawBest)
    addiu $a1, $a1, %lo(TrickScreenDrawBest)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawUnits)
    addiu $a1, $a1, %lo(TrickScreenDrawUnits)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005DD0C TrickScreenSumsEnd
# WHAT IT DOES: Shows the sums until the race is taken down.
# HOW: Only draws.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenSumsEnd, "ax", @progbits
.globl TrickScreenSumsEnd
TrickScreenSumsEnd:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawSums)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(TrickScreenDrawSums)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005DD88 TrickScreenSumsAwaitButton
# WHAT IT DOES: Shows the finished sums until the player presses A.
# HOW: With a new record the five best come next, and end the results; without one
#   the results end here.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenSumsAwaitButton, "ax", @progbits
.globl TrickScreenSumsAwaitButton
TrickScreenSumsAwaitButton:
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
    lui $a1, %hi(TrickScreenBestAwaitButton)
    addiu $a1, $a1, %lo(TrickScreenBestAwaitButton)
    jal ObjectSetUpdate
     move $a0, $s0
    b 2f
     nop
1:
    lw $t9, 0x0($v0)
    lui $a1, %hi(TrickScreenSumsEnd)
    ori $t0, $t9, 0x10
    sw $t0, 0x0($v0)
    addiu $a1, $a1, %lo(TrickScreenSumsEnd)
    jal ObjectSetUpdate
     move $a0, $s0
2:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawSums)
    addiu $a1, $a1, %lo(TrickScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005DE6C TrickScreenPay
# WHAT IT DOES: Pays the prizes out into the player's money.
# HOW: 8 of each a frame, or all at once while A is down. The money stops at
#   999999. A sound every third frame, another at the end.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenPay, "ax", @progbits
.globl TrickScreenPay
TrickScreenPay:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x1A($a0)
    move $s0, $a0
    bne $v0, $zero, 1f
     addiu $t7, $v0, -0x1
    li $t6, 0x2
    sh $t6, 0x1A($a0)
    li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    b 2f
     lh $v0, 0x1E($s0)
1:
    sh $t7, 0x1A($s0)
    lh $v0, 0x1E($s0)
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
    lh $t2, 0x1E($s0)
    addiu $a1, $a1, %lo(buttons_pressed)
    subu $t3, $t2, $v0
    lh $v0, 0x20($s0)
    sh $t3, 0x1E($s0)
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
    lh $t8, 0x20($s0)
    lui $t7, 0xF                         # 0x000F423F
    subu $t9, $t8, $v0
    lh $v0, 0x22($s0)
    sh $t9, 0x20($s0)
    slti $at, $v0, 0x8
    bne $at, $zero, 5f
     ori $t7, $t7, 0x423F
    lw $t0, 0x0($a1)
    nop
    andi $t1, $t0, 0x8000
    bne $t1, $zero, 5f
     nop
    li $v0, 0x8
5:
    lw $t2, 0xC($a0)
    lui $at, 0xF                         # 0x000F4240
    addu $t3, $t2, $v0
    sw $t3, 0xC($a0)
    lh $t4, 0x22($s0)
    ori $at, $at, 0x4240
    subu $t5, $t4, $v0
    sh $t5, 0x22($s0)
    lw $t6, 0xC($a0)
    nop
    slt $at, $t6, $at
    bne $at, $zero, 6f
     nop
    sw $t7, 0xC($a0)
6:
    lh $t8, 0x1E($s0)
    nop
    bne $t8, $zero, 7f
     nop
    lh $t9, 0x20($s0)
    nop
    bne $t9, $zero, 7f
     nop
    lh $t0, 0x22($s0)
    li $a0, 0x2
    bne $t0, $zero, 7f
     nop
    jal SoundPlay
     li $a1, 0x32
    li $t1, 0x14
    lui $a1, %hi(TrickScreenSumsAwaitButton)
    sh $t1, 0x1A($s0)
    addiu $a1, $a1, %lo(TrickScreenSumsAwaitButton)
    jal ObjectSetUpdate
     move $a0, $s0
7:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawSums)
    addiu $a1, $a1, %lo(TrickScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005E064 TrickScreenShowAll
# WHAT IT DOES: Shows all sums a little longer before they are paid out.
# HOW: Waits for the timer, then the next step.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenShowAll, "ax", @progbits
.globl TrickScreenShowAll
TrickScreenShowAll:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1A($a0)
    li $t6, 0x3
    addiu $t8, $t7, -0x1
    sh $t8, 0x1A($a0)
    lh $t9, 0x1A($a0)
    move $s0, $a0
    bne $t9, $zero, 1f
     sh $t6, 0x1C($a0)
    lui $a1, %hi(TrickScreenPay)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(TrickScreenPay)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawSums)
    addiu $a1, $a1, %lo(TrickScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005E10C TrickScreenShowMoney
# WHAT IT DOES: Shows all sums, the money among them.
# HOW: Waits for the timer, then the next step.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenShowMoney, "ax", @progbits
.globl TrickScreenShowMoney
TrickScreenShowMoney:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1A($a0)
    li $t6, 0x3
    addiu $t8, $t7, -0x1
    sh $t8, 0x1A($a0)
    lh $t9, 0x1A($a0)
    move $s0, $a0
    bne $t9, $zero, 1f
     sh $t6, 0x1C($a0)
    li $t0, 0xA
    lui $a1, %hi(TrickScreenShowAll)
    sh $t0, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(TrickScreenShowAll)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawSums)
    addiu $a1, $a1, %lo(TrickScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005E1BC TrickScreenShowComplete
# WHAT IT DOES: Shows the prizes down to the one for finishing.
# HOW: Waits for the timer, then a sound and the next one.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenShowComplete, "ax", @progbits
.globl TrickScreenShowComplete
TrickScreenShowComplete:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1A($a0)
    li $t6, 0x2
    addiu $t8, $t7, -0x1
    sh $t8, 0x1A($a0)
    lh $t9, 0x1A($a0)
    move $s0, $a0
    bne $t9, $zero, 1f
     sh $t6, 0x1C($a0)
    li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    li $t0, 0x14
    lui $a1, %hi(TrickScreenShowMoney)
    sh $t0, 0x1A($s0)
    addiu $a1, $a1, %lo(TrickScreenShowMoney)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawSums)
    addiu $a1, $a1, %lo(TrickScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005E27C TrickScreenShowMakePrize
# WHAT IT DOES: Shows the prizes for points and tricks.
# HOW: Waits for the timer, then a sound and the next one.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenShowMakePrize, "ax", @progbits
.globl TrickScreenShowMakePrize
TrickScreenShowMakePrize:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t7, 0x1A($a0)
    li $t6, 0x1
    addiu $t8, $t7, -0x1
    sh $t8, 0x1A($a0)
    lh $t9, 0x1A($a0)
    move $s0, $a0
    bne $t9, $zero, 1f
     sh $t6, 0x1C($a0)
    li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    li $t0, 0x14
    lui $a1, %hi(TrickScreenShowComplete)
    sh $t0, 0x1A($s0)
    addiu $a1, $a1, %lo(TrickScreenShowComplete)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawSums)
    addiu $a1, $a1, %lo(TrickScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005E33C TrickScreenShowTrickPrize
# WHAT IT DOES: Shows the prize for the points.
# HOW: Waits for the timer, then a sound and the next one.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenShowTrickPrize, "ax", @progbits
.globl TrickScreenShowTrickPrize
TrickScreenShowTrickPrize:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1A($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    sh $zero, 0x1C($a0)
    bne $t8, $zero, 1f
     li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    li $t9, 0x14
    lui $a1, %hi(TrickScreenShowMakePrize)
    sh $t9, 0x1A($s0)
    addiu $a1, $a1, %lo(TrickScreenShowMakePrize)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawSums)
    addiu $a1, $a1, %lo(TrickScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005E3F8 TrickScreenShowPoints
# WHAT IT DOES: Shows points and headings, then the first prize too.
# HOW: 20 frames, and a sound for the change.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenShowPoints, "ax", @progbits
.globl TrickScreenShowPoints
TrickScreenShowPoints:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1A($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    li $t9, 0x14
    bne $t8, $zero, 1f
     li $a1, 0x32
    sh $t9, 0x1A($a0)
    jal SoundPlay
     li $a0, 0x1A
    lui $a1, %hi(TrickScreenShowTrickPrize)
    addiu $a1, $a1, %lo(TrickScreenShowTrickPrize)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005E498 TrickScreenFadeIn
# WHAT IT DOES: Fades points and headings in.
# HOW: 16 steps.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenFadeIn, "ax", @progbits
.globl TrickScreenFadeIn
TrickScreenFadeIn:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x18($a0)
    move $s0, $a0
    addiu $t7, $t6, 0x10
    sh $t7, 0x18($a0)
    lh $t8, 0x18($a0)
    li $t9, 0x14
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     li $t0, 0xFF
    lui $a1, %hi(TrickScreenShowPoints)
    sh $t9, 0x1A($a0)
    sh $t0, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(TrickScreenShowPoints)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TrickScreenDrawPoints)
    addiu $a1, $a1, %lo(TrickScreenDrawPoints)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawPointHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawPointHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(TrickScreenDrawHeadings)
    addiu $a1, $a1, %lo(TrickScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005E534 TrickScreenInit
# WHAT IT DOES: Sets up the screen and works out the prizes.
# HOW: 300 for finishing; 3 a point and 10 a trick, neither when the time ran out.
# Entry: the object. Exit: nothing.
.section .text.TrickScreenInit, "ax", @progbits
.globl TrickScreenInit
TrickScreenInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x12C
    sh $zero, 0x18($a0)
    sh $zero, 0x20($a0)
    sh $t6, 0x22($a0)
    lui $t7, %hi(time_up)
    lbu $t7, %lo(time_up)($t7)
    lui $v0, %hi(riders)
    beq $t7, $zero, 1f
     lui $a1, %hi(TrickScreenFadeIn)
    sh $zero, 0x1E($a0)
    b 2f
     sh $zero, 0x20($a0)
1:
    addiu $v0, $v0, %lo(riders)
    lh $t8, 0x2C0($v0)
    nop
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sh $t9, 0x1E($a0)
    lb $t0, 0x2C3($v0)
    nop
    sll $t1, $t0, 2
    addu $t1, $t1, $t0
    sll $t1, $t1, 1
    sh $t1, 0x20($a0)
2:
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(TrickScreenFadeIn)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
