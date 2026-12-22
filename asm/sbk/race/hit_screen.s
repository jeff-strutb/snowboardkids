# The end of the shooting course: the targets hit, the prizes for them, and the
# course's five best counts. The prizes run into the player's money.

.set noreorder
.set noat
.set nomacro

# @routine 8005A31C HitScreenDrawHits
# WHAT IT DOES: Draws the count of targets hit.
# HOW: A picture and two figures, a blank ten left out; through the fade while
#   the screen fades in.
# Entry: the object. Exit: nothing.
.section .text.HitScreenDrawHits, "ax", @progbits
.globl HitScreenDrawHits
HitScreenDrawHits:
    addiu $sp, $sp, -0x68
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x18($a0)
    li $at, 0xFF
    beq $t6, $at, 1f
     move $a3, $a0
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t0, 0xFC11                      # 0xFC119623
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    lui $t1, 0xFF2F                      # 0xFF2FFFFF
    ori $t1, $t1, 0xFFFF
    ori $t0, $t0, 0x9623
    sw $t0, 0x0($v0)
    sw $t1, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t3, 0xB900                      # 0xB900031D
    addiu $t2, $v0, 0x8
    sw $t2, 0x0($s0)
    lui $t4, 0x50                        # 0x00504240
    ori $t4, $t4, 0x4240
    ori $t3, $t3, 0x31D
    sw $t3, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0xFA00                      # 0xFA000000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    sw $t6, 0x0($v0)
    lh $t7, 0x18($a3)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v0)
1:
    lui $a0, %hi(loaded_blocks+0x3E)
    lui $s0, %hi(gfx_next)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    addiu $s0, $s0, %lo(gfx_next)
    jal MemoryAddress
     sw $a3, 0x68($sp)
    li $a0, -0x6C
    li $a1, -0x24
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x20
    lui $a2, %hi(first_rider_targets_hit)
    lh $a2, %lo(first_rider_targets_hit)($a2)
    lui $a1, %hi(D_800E12E0)
    addiu $a1, $a1, %lo(D_800E12E0)
    jal sprintf
     addiu $a0, $sp, 0x3C
    lbu $t0, 0x3C($sp)
    li $at, 0x20
    beq $t0, $at, 2f
     lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lbu $a3, 0x3C($sp)
    li $a0, -0x4C
    addiu $a3, $a3, -0x5
    andi $t1, $a3, 0xFFFF
    move $a3, $t1
    li $a1, -0x1C
    jal SpriteDraw
     move $a2, $v0
2:
    lui $a0, %hi(loaded_blocks+0x3E)
    li $t2, -0x44
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     sw $t2, 0x64($sp)
    lbu $a3, 0x3D($sp)
    lh $a0, 0x66($sp)
    addiu $a3, $a3, -0x5
    andi $t3, $a3, 0xFFFF
    move $a3, $t3
    li $a1, -0x1C
    jal SpriteDraw
     move $a2, $v0
    lw $t4, 0x68($sp)
    li $at, 0xFF
    lh $t5, 0x18($t4)
    lui $t7, 0x600                       # 0x06000000
    beq $t5, $at, 3f
     lui $t8, %hi(flat_dl)
    lw $v0, 0x0($s0)
    addiu $t8, $t8, %lo(flat_dl)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8005A4BC HitScreenDrawSums
# WHAT IT DOES: Draws the prizes still to be paid out and the money, as far as they
#   are shown yet.
# HOW: One under the other; without a perfect prize its line closes up.
# Entry: the object. Exit: nothing.
.section .text.HitScreenDrawSums, "ax", @progbits
.globl HitScreenDrawSums
HitScreenDrawSums:
    addiu $sp, $sp, -0x70
    li $t6, -0x47
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $t6, 0x68($sp)
    lh $t7, 0x24($a0)
    move $a3, $a0
    bne $t7, $zero, 1f
     li $t8, -0x33
    sw $t8, 0x68($sp)
1:
    lh $v0, 0x1C($a3)
    sw $a3, 0x70($sp)
    bltz $v0, 5f
     li $s1, 0x20
    lui $a1, %hi(D_800E12E4)
    lh $a2, 0x1E($a3)
    sw $a3, 0x70($sp)
    addiu $a1, $a1, %lo(D_800E12E4)
    jal sprintf
     addiu $a0, $sp, 0x40
    lui $s3, %hi(loaded_blocks)
    lh $s2, 0x6A($sp)
    addiu $s3, $s3, %lo(loaded_blocks)
    addiu $s0, $sp, 0x40
    li $s4, 0x20
2:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 4f
     nop
    beq $s4, $v0, 3f
     nop
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t1, $a3, 0xFFFF
    sra $t0, $a1, 16
    sra $t9, $a0, 16
    move $a0, $t9
    move $a1, $t0
    move $a3, $t1
    jal SpriteDraw
     move $a2, $v0
3:
    addiu $s1, $s1, 0x8
    b 2b
     addiu $s0, $s0, 0x1
4:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t3, $a1, 16
    sra $t2, $a0, 16
    move $a0, $t2
    move $a1, $t3
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $t4, 0x68($sp)
    lw $t6, 0x70($sp)
    addiu $t5, $t4, 0x28
    sw $t5, 0x68($sp)
    lh $v0, 0x1C($t6)
    nop
5:
    lw $a3, 0x70($sp)
    lui $s3, %hi(loaded_blocks)
    addiu $s3, $s3, %lo(loaded_blocks)
    blez $v0, 9f
     li $s4, 0x20
    sw $a3, 0x70($sp)
    lh $t7, 0x24($a3)
    move $s1, $s4
    beq $t7, $zero, 9f
     addiu $a0, $sp, 0x40
    lui $a1, %hi(D_800E12E8)
    lh $a2, 0x20($a3)
    sw $a3, 0x70($sp)
    addiu $a1, $a1, %lo(D_800E12E8)
    jal sprintf
     move $v1, $zero
    lh $s2, 0x6A($sp)
    addiu $s0, $sp, 0x40
6:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 8f
     nop
    beq $s4, $v0, 7f
     nop
    lh $a0, 0x3E($s3)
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
    jal SpriteDraw
     move $a2, $v0
7:
    addiu $s1, $s1, 0x8
    b 6b
     addiu $s0, $s0, 0x1
8:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t2, $a1, 16
    sra $t1, $a0, 16
    move $a0, $t1
    move $a1, $t2
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $t3, 0x68($sp)
    lw $t5, 0x70($sp)
    addiu $t4, $t3, 0x28
    sw $t4, 0x68($sp)
    lh $v0, 0x1C($t5)
    nop
9:
    lw $a3, 0x70($sp)
    slti $at, $v0, 0x2
    bne $at, $zero, 13f
     lui $a1, %hi(D_800E12EC)
    lh $a2, 0x22($a3)
    move $s1, $s4
    sw $a3, 0x70($sp)
    addiu $a1, $a1, %lo(D_800E12EC)
    addiu $a0, $sp, 0x40
    jal sprintf
     move $v1, $zero
    lh $s2, 0x6A($sp)
    addiu $s0, $sp, 0x40
10:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 12f
     nop
    beq $s4, $v0, 11f
     nop
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t8, $a3, 0xFFFF
    sra $t7, $a1, 16
    sra $t6, $a0, 16
    move $a0, $t6
    move $a1, $t7
    move $a3, $t8
    jal SpriteDraw
     move $a2, $v0
11:
    addiu $s1, $s1, 0x8
    b 10b
     addiu $s0, $s0, 0x1
12:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s2, 16
    sra $t0, $a1, 16
    sra $t9, $a0, 16
    move $a0, $t9
    move $a1, $t0
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $t1, 0x68($sp)
    lw $t3, 0x70($sp)
    addiu $t2, $t1, 0x28
    sw $t2, 0x68($sp)
    lh $v0, 0x1C($t3)
    nop
13:
    slti $at, $v0, 0x3
    bne $at, $zero, 17f
     lui $a2, %hi(riders+0xC)
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E12F0)
    li $s1, 0x18
    addiu $a1, $a1, %lo(D_800E12F0)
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
    andi $t6, $a3, 0xFFFF
    sra $t5, $a1, 16
    sra $t4, $a0, 16
    move $a0, $t4
    move $a1, $t5
    move $a3, $t6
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
    sra $t8, $a1, 16
    sra $t7, $a0, 16
    move $a0, $t7
    move $a1, $t8
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
17:
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8005A884 HitScreenDrawBest
# WHAT IT DOES: Draws the course's five best counts with rider and board.
# HOW: The new one, if it is among them, blinks in a colour of its own; the first
#   three have another than the rest.
# Entry: the object. Exit: nothing.
.section .text.HitScreenDrawBest, "ax", @progbits
.globl HitScreenDrawBest
HitScreenDrawBest:
    addiu $sp, $sp, -0x88
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s4, 0x30($sp)
    sw $fp, 0x40($sp)
    sw $s5, 0x34($sp)
    sw $s0, 0x20($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s6, %hi(save_records)
    lui $s7, %hi(course)
    sw $ra, 0x44($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $a0, 0x88($sp)
    li $s5, -0x50
    addiu $s7, $s7, %lo(course)
    addiu $s6, $s6, %lo(save_records)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    li $fp, 0x20
1:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    sll $s2, $s5, 16
    sra $t6, $s2, 16
    sll $a1, $t6, 16
    addiu $a3, $s0, 0x77
    andi $t8, $a3, 0xFFFF
    sra $t7, $a1, 16
    move $a1, $t7
    move $a3, $t8
    move $s2, $t6
    li $a0, -0x8
    jal SpriteDraw
     move $a2, $v0
    lw $t9, 0x88($sp)
    lui $t1, %hi(frames_built)
    lhu $t0, 0x10($t9)
    slti $at, $s0, 0x3
    bne $s0, $t0, 2f
     addiu $a0, $sp, 0x54
    lh $t1, %lo(frames_built)($t1)
    nop
    andi $t2, $t1, 0x1
    beq $t2, $zero, 2f
     nop
    b 3f
     li $s1, 0x10
2:
    beq $at, $zero, 3f
     li $s1, 0xD
    b 3f
     li $s1, 0xC
3:
    lh $t3, 0x0($s7)
    lui $a1, %hi(D_800E12F4)
    sll $t4, $t3, 2
    addu $t4, $t4, $t3
    addu $t5, $s6, $t4
    addu $t6, $t5, $s0
    lbu $a2, 0x7832($t6)
    jal sprintf
     addiu $a1, $a1, %lo(D_800E12F4)
    lbu $t7, 0x54($sp)
    nop
    beq $fp, $t7, 4f
     lbu $t0, 0x55($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x54($sp)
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
    lbu $t0, 0x55($sp)
4:
    nop
    beq $fp, $t0, 5f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     andi $s3, $s1, 0xFFFF
    lbu $a3, 0x55($sp)
    sll $a1, $s2, 16
    addiu $a3, $a3, -0x5
    andi $t2, $a3, 0xFFFF
    sra $t1, $a1, 16
    move $a1, $t1
    move $a3, $t2
    li $a0, 0x18
    move $a2, $v0
    jal SpriteDrawRecoloured
     sw $s3, 0x10($sp)
5:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lh $t4, 0x0($s7)
    sll $a1, $s2, 16
    sll $t5, $t4, 2
    addu $t5, $t5, $t4
    addu $t6, $s6, $t5
    addu $t7, $t6, $s0
    lbu $a3, 0x7869($t7)
    sra $t3, $a1, 16
    andi $t8, $a3, 0x7
    addiu $a3, $t8, 0x51
    andi $t9, $a3, 0xFFFF
    move $a3, $t9
    move $a1, $t3
    li $a0, 0x46
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lh $t1, 0x0($s7)
    sll $a1, $s2, 16
    sll $t2, $t1, 2
    addu $t2, $t2, $t1
    addu $t3, $s6, $t2
    addu $t4, $t3, $s0
    lbu $a3, 0x7869($t4)
    sra $t0, $a1, 16
    sra $t5, $a3, 3
    addiu $a3, $t5, 0x7C
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    move $a1, $t0
    li $a0, 0x58
    jal SpriteDraw
     move $a2, $v0
    addiu $s0, $s0, 0x1
    li $at, 0x5
    bne $s0, $at, 1b
     addiu $s5, $s5, 0x20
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

# @routine 8005AAE4 HitScreenDrawTargets
# WHAT IT DOES: Draws how many targets there were, and "Time Out" when it was.
# HOW: Through the fade while the screen fades in.
# Entry: the object. Exit: nothing.
.section .text.HitScreenDrawTargets, "ax", @progbits
.globl HitScreenDrawTargets
HitScreenDrawTargets:
    addiu $sp, $sp, -0x48
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x18($a0)
    li $at, 0xFF
    beq $t6, $at, 1f
     move $a3, $a0
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t0, 0xFC11                      # 0xFC119623
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    lui $t1, 0xFF2F                      # 0xFF2FFFFF
    ori $t1, $t1, 0xFFFF
    ori $t0, $t0, 0x9623
    sw $t0, 0x0($v0)
    sw $t1, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t3, 0xB900                      # 0xB900031D
    addiu $t2, $v0, 0x8
    sw $t2, 0x0($s0)
    lui $t4, 0x50                        # 0x00504240
    ori $t4, $t4, 0x4240
    ori $t3, $t3, 0x31D
    sw $t3, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0xFA00                      # 0xFA000000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    sw $t6, 0x0($v0)
    lh $t7, 0x18($a3)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v0)
1:
    lui $a2, %hi(target_count)
    lui $s0, %hi(gfx_next)
    lh $a2, %lo(target_count)($a2)
    lui $a1, %hi(D_800E12F8)
    addiu $s0, $s0, %lo(gfx_next)
    addiu $a1, $a1, %lo(D_800E12F8)
    addiu $a0, $sp, 0x3C
    jal sprintf
     sw $a3, 0x48($sp)
    lui $a2, %hi(D_800E12FC)
    addiu $a2, $a2, %lo(D_800E12FC)
    li $a0, -0x54
    li $a1, -0x14
    jal SmallLettersWrite
     li $a3, 0x6
    li $a0, -0x3C
    li $a1, -0x14
    addiu $a2, $sp, 0x3C
    jal SmallLettersWrite
     li $a3, 0x6
    lui $t0, %hi(time_up)
    lbu $t0, %lo(time_up)($t0)
    li $a0, -0x68
    beq $t0, $zero, 2f
     li $a1, -0x4
    lui $a2, %hi(D_800E1300)
    addiu $a2, $a2, %lo(D_800E1300)
    jal SmallLettersWrite
     li $a3, 0x4
2:
    lw $t1, 0x48($sp)
    li $at, 0xFF
    lh $t2, 0x18($t1)
    lui $t4, 0x600                       # 0x06000000
    beq $t2, $at, 3f
     lui $t5, %hi(flat_dl)
    lw $v0, 0x0($s0)
    addiu $t5, $t5, %lo(flat_dl)
    addiu $t3, $v0, 0x8
    sw $t3, 0x0($s0)
    sw $t5, 0x4($v0)
    sw $t4, 0x0($v0)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8005AC44 HitScreenDrawHeadings
# WHAT IT DOES: Draws the headings of the sums.
# HOW: A hit is worth 50, or 1 when the time ran out. Without a perfect prize its
#   line closes up.
# Entry: the object. Exit: nothing.
.section .text.HitScreenDrawHeadings, "ax", @progbits
.globl HitScreenDrawHeadings
HitScreenDrawHeadings:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x18($a0)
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
    lh $t7, 0x18($s2)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v0)
1:
    lh $t0, 0x24($s2)
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    bne $t0, $zero, 2f
     li $s0, -0x50
    li $s0, -0x3C
2:
    lui $t1, %hi(time_up)
    lbu $t1, %lo(time_up)($t1)
    li $a0, -0xC
    beq $t1, $zero, 3f
     sll $a1, $s0, 16
    sll $a1, $s0, 16
    sra $t2, $a1, 16
    lui $a2, %hi(D_800E130C)
    addiu $a2, $a2, %lo(D_800E130C)
    move $a1, $t2
    li $a0, -0x8
    jal SmallLettersWrite
     li $a3, 0x5
    b 4f
     lh $t4, 0x24($s2)
3:
    sra $t3, $a1, 16
    lui $a2, %hi(D_800E1320)
    addiu $a2, $a2, %lo(D_800E1320)
    move $a1, $t3
    jal SmallLettersWrite
     li $a3, 0x5
    lh $t4, 0x24($s2)
4:
    addiu $s0, $s0, 0x28
    beq $t4, $zero, 5f
     li $a0, -0xC
    sll $a1, $s0, 16
    sra $t5, $a1, 16
    lui $a2, %hi(D_800E1334)
    addiu $a2, $a2, %lo(D_800E1334)
    move $a1, $t5
    jal SmallLettersWrite
     li $a3, 0x5
    addiu $s0, $s0, 0x28
5:
    sll $a1, $s0, 16
    sra $t6, $a1, 16
    lui $a2, %hi(D_800E1344)
    addiu $a2, $a2, %lo(D_800E1344)
    move $a1, $t6
    li $a0, -0x8
    jal SmallLettersWrite
     li $a3, 0x5
    addiu $s0, $s0, 0x28
    sll $a1, $s0, 16
    sra $t7, $a1, 16
    lui $a2, %hi(D_800E1358)
    addiu $a2, $a2, %lo(D_800E1358)
    move $a1, $t7
    li $a0, 0x4
    jal SmallLettersWrite
     li $a3, 0x5
    lh $t8, 0x18($s2)
    li $at, 0xFF
    beq $t8, $at, 6f
     lui $t0, 0x600                       # 0x06000000
    lw $v0, 0x0($s1)
    lui $t1, %hi(flat_dl)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s1)
    addiu $t1, $t1, %lo(flat_dl)
    sw $t1, 0x4($v0)
    sw $t0, 0x0($v0)
6:
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8005AE1C HitScreenDrawUnits
# WHAT IT DOES: Draws "Hit" after each of the five best.
# HOW: The first three in one colour, the rest in another.
# Entry: the object. Exit: nothing.
.section .text.HitScreenDrawUnits, "ax", @progbits
.globl HitScreenDrawUnits
HitScreenDrawUnits:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lui $a2, %hi(D_800E1368)
    addiu $a2, $a2, %lo(D_800E1368)
    li $a0, 0x20
    li $a1, -0x48
    jal SmallLettersWrite
     li $a3, 0x6
    lui $a2, %hi(D_800E136C)
    addiu $a2, $a2, %lo(D_800E136C)
    li $a0, 0x20
    li $a1, -0x28
    jal SmallLettersWrite
     li $a3, 0x6
    lui $a2, %hi(D_800E1370)
    addiu $a2, $a2, %lo(D_800E1370)
    li $a0, 0x20
    li $a1, -0x8
    jal SmallLettersWrite
     li $a3, 0x6
    lui $a2, %hi(D_800E1374)
    addiu $a2, $a2, %lo(D_800E1374)
    li $a0, 0x20
    li $a1, 0x18
    jal SmallLettersWrite
     li $a3, 0x4
    lui $a2, %hi(D_800E1378)
    addiu $a2, $a2, %lo(D_800E1378)
    li $a0, 0x20
    li $a1, 0x38
    jal SmallLettersWrite
     li $a3, 0x4
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005AEB0 HitScreenBestEnd
# WHAT IT DOES: Shows the five best until the race is taken down.
# HOW: Only draws.
# Entry: the object. Exit: nothing.
.section .text.HitScreenBestEnd, "ax", @progbits
.globl HitScreenBestEnd
HitScreenBestEnd:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawBest)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(HitScreenDrawBest)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawUnits)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(HitScreenDrawUnits)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005AF2C HitScreenBestAwaitButton
# WHAT IT DOES: Shows the five best until the player presses A.
# HOW: Then sets the flag that ends the results.
# Entry: the object. Exit: nothing.
.section .text.HitScreenBestAwaitButton, "ax", @progbits
.globl HitScreenBestAwaitButton
HitScreenBestAwaitButton:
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
    lui $a1, %hi(HitScreenBestEnd)
    ori $t9, $t8, 0x10
    sw $t9, 0x0($v0)
    addiu $a1, $a1, %lo(HitScreenBestEnd)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawBest)
    addiu $a1, $a1, %lo(HitScreenDrawBest)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawUnits)
    addiu $a1, $a1, %lo(HitScreenDrawUnits)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005AFEC HitScreenSumsEnd
# WHAT IT DOES: Shows the sums until the race is taken down.
# HOW: Only draws.
# Entry: the object. Exit: nothing.
.section .text.HitScreenSumsEnd, "ax", @progbits
.globl HitScreenSumsEnd
HitScreenSumsEnd:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawSums)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(HitScreenDrawSums)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005B068 HitScreenSumsAwaitButton
# WHAT IT DOES: Shows the finished sums until the player presses A.
# HOW: With a new record the five best come next, and end the results; without one
#   the results end here.
# Entry: the object. Exit: nothing.
.section .text.HitScreenSumsAwaitButton, "ax", @progbits
.globl HitScreenSumsAwaitButton
HitScreenSumsAwaitButton:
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
    lui $a1, %hi(HitScreenBestAwaitButton)
    addiu $a1, $a1, %lo(HitScreenBestAwaitButton)
    jal ObjectSetUpdate
     move $a0, $s0
    b 2f
     nop
1:
    lw $t9, 0x0($v0)
    lui $a1, %hi(HitScreenSumsEnd)
    ori $t0, $t9, 0x10
    sw $t0, 0x0($v0)
    addiu $a1, $a1, %lo(HitScreenSumsEnd)
    jal ObjectSetUpdate
     move $a0, $s0
2:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawSums)
    addiu $a1, $a1, %lo(HitScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B14C HitScreenPay
# WHAT IT DOES: Pays the prizes out into the player's money.
# HOW: 8 of each a frame, or all at once while A is down. The money stops at
#   999999. A sound every third frame, another at the end.
# Entry: the object. Exit: nothing.
.section .text.HitScreenPay, "ax", @progbits
.globl HitScreenPay
HitScreenPay:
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
    lui $a1, %hi(HitScreenSumsAwaitButton)
    sh $t1, 0x1A($s0)
    addiu $a1, $a1, %lo(HitScreenSumsAwaitButton)
    jal ObjectSetUpdate
     move $a0, $s0
7:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawSums)
    addiu $a1, $a1, %lo(HitScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B344 HitScreenShowAll
# WHAT IT DOES: Shows all sums a little longer before they are paid out.
# HOW: Waits for the timer, then the next step.
# Entry: the object. Exit: nothing.
.section .text.HitScreenShowAll, "ax", @progbits
.globl HitScreenShowAll
HitScreenShowAll:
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
    lui $a1, %hi(HitScreenPay)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HitScreenPay)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawSums)
    addiu $a1, $a1, %lo(HitScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B3EC HitScreenShowMoney
# WHAT IT DOES: Shows all sums, the money among them.
# HOW: Waits for the timer, then the next step.
# Entry: the object. Exit: nothing.
.section .text.HitScreenShowMoney, "ax", @progbits
.globl HitScreenShowMoney
HitScreenShowMoney:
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
    lui $a1, %hi(HitScreenShowAll)
    sh $t0, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HitScreenShowAll)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawSums)
    addiu $a1, $a1, %lo(HitScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B49C HitScreenShowComplete
# WHAT IT DOES: Shows the prizes down to the one for finishing.
# HOW: Waits for the timer, then a sound and the next one.
# Entry: the object. Exit: nothing.
.section .text.HitScreenShowComplete, "ax", @progbits
.globl HitScreenShowComplete
HitScreenShowComplete:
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
    lui $a1, %hi(HitScreenShowMoney)
    sh $t0, 0x1A($s0)
    addiu $a1, $a1, %lo(HitScreenShowMoney)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawSums)
    addiu $a1, $a1, %lo(HitScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B55C HitScreenShowPerfect
# WHAT IT DOES: Shows the prizes down to the perfect one.
# HOW: Waits for the timer, then a sound and the next one.
# Entry: the object. Exit: nothing.
.section .text.HitScreenShowPerfect, "ax", @progbits
.globl HitScreenShowPerfect
HitScreenShowPerfect:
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
    lui $a1, %hi(HitScreenShowComplete)
    sh $t0, 0x1A($s0)
    addiu $a1, $a1, %lo(HitScreenShowComplete)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawSums)
    addiu $a1, $a1, %lo(HitScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B61C HitScreenShowHitPrize
# WHAT IT DOES: Shows the prize for the hits.
# HOW: Waits for the timer, then a sound and the next one; the perfect prize is
#   passed over when it was not won.
# Entry: the object. Exit: nothing.
.section .text.HitScreenShowHitPrize, "ax", @progbits
.globl HitScreenShowHitPrize
HitScreenShowHitPrize:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1A($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    sh $zero, 0x1C($a0)
    bne $t8, $zero, 2f
     li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    lh $t0, 0x24($s0)
    li $t9, 0x14
    beq $t0, $zero, 1f
     sh $t9, 0x1A($s0)
    lui $a1, %hi(HitScreenShowPerfect)
    addiu $a1, $a1, %lo(HitScreenShowPerfect)
    jal ObjectSetUpdate
     move $a0, $s0
    b 2f
     nop
1:
    lui $a1, %hi(HitScreenShowComplete)
    addiu $a1, $a1, %lo(HitScreenShowComplete)
    jal ObjectSetUpdate
     move $a0, $s0
2:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawSums)
    addiu $a1, $a1, %lo(HitScreenDrawSums)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B6F8 HitScreenShowHits
# WHAT IT DOES: Shows count and headings, then the first prize too.
# HOW: 20 frames, and a sound for the change.
# Entry: the object. Exit: nothing.
.section .text.HitScreenShowHits, "ax", @progbits
.globl HitScreenShowHits
HitScreenShowHits:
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
    lui $a1, %hi(HitScreenShowHitPrize)
    addiu $a1, $a1, %lo(HitScreenShowHitPrize)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B798 HitScreenFadeIn
# WHAT IT DOES: Fades count and headings in.
# HOW: 16 steps.
# Entry: the object. Exit: nothing.
.section .text.HitScreenFadeIn, "ax", @progbits
.globl HitScreenFadeIn
HitScreenFadeIn:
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
    lui $a1, %hi(HitScreenShowHits)
    sh $t9, 0x1A($a0)
    sh $t0, 0x18($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HitScreenShowHits)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(HitScreenDrawHits)
    addiu $a1, $a1, %lo(HitScreenDrawHits)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawTargets)
    addiu $a1, $a1, %lo(HitScreenDrawTargets)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(HitScreenDrawHeadings)
    addiu $a1, $a1, %lo(HitScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005B834 HitScreenInit
# WHAT IT DOES: Sets up the screen and works out the prizes.
# HOW: 300 for finishing, 100 on course 9; 50 a hit and 1000 more for all of them,
#   or 1 a hit when the time ran out.
# Entry: the object. Exit: nothing.
.section .text.HitScreenInit, "ax", @progbits
.globl HitScreenInit
HitScreenInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x12C
    sh $zero, 0x18($a0)
    sh $zero, 0x24($a0)
    sh $zero, 0x20($a0)
    sh $t6, 0x22($a0)
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    li $at, 0x9
    bne $t7, $at, 1f
     lui $t9, %hi(time_up)
    li $t8, 0x64
    sh $t8, 0x22($a0)
1:
    lbu $t9, %lo(time_up)($t9)
    lui $v0, %hi(riders)
    beq $t9, $zero, 2f
     lui $a1, %hi(HitScreenFadeIn)
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    lh $t0, 0x574($v0)
    b 3f
     sh $t0, 0x1E($a0)
2:
    addiu $v0, $v0, %lo(riders)
    lh $t1, 0x574($v0)
    li $t5, 0x1
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 3
    addu $t2, $t2, $t1
    sll $t2, $t2, 1
    sh $t2, 0x1E($a0)
    lh $t4, 0x576($v0)
    lh $t3, 0x574($v0)
    li $t6, 0x3E8
    bne $t3, $t4, 3f
     nop
    sh $t5, 0x24($a0)
    sh $t6, 0x20($a0)
3:
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(HitScreenFadeIn)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
