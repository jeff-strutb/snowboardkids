# The shots a rider fires: five kinds that seek the nearest rider ahead, and
# the snowball a snowman throws, which flies straight on. Each kind has a
# routine that draws it, one that moves it and one that starts it, alike but
# for the numbers and what happens at the end.

.set noreorder
.set noat
.set nomacro

# @routine 80049440 ShotSeek
# WHAT IT DOES: Finds the rider a shot should turn to.
# HOW: Passes over its owner, riders not taking part, those flicker_timer protects and
#   those in the states of flags 0x402000. Of the ones within reach each way
#   and no more than 79 degrees to either side it takes the nearest.
# Entry: where the shot is, its reach, its heading, its owner, where to put the
#   direction. Exit: the rider or -1; *way, the direction to him.
.section .text.ShotSeek, "ax", @progbits
.globl ShotSeek
ShotSeek:
    addiu $sp, $sp, -0x90
    sw $fp, 0x38($sp)
    sll $fp, $a3, 16
    sra $t6, $fp, 16
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    move $s4, $a1
    move $s5, $a0
    move $fp, $t6
    sw $ra, 0x3C($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a2, 0x98($sp)
    sw $a3, 0x9C($sp)
    addiu $s6, $a1, 0x1000
    li $s7, -0x1
    move $s2, $zero
1:
    beq $fp, $s2, 5f
     sll $t7, $s2, 2
    subu $t7, $t7, $s2
    sll $t7, $t7, 5
    addu $t7, $t7, $s2
    sll $t7, $t7, 2
    subu $t7, $t7, $s2
    lui $t8, %hi(riders)
    addiu $t8, $t8, %lo(riders)
    sll $t7, $t7, 2
    addu $v1, $t7, $t8
    lh $t9, 0x320($v1)
    lui $at, 0x40                        # 0x00402000
    bne $t9, $zero, 5f
     nop
    lw $t0, 0x2FC($v1)
    ori $at, $at, 0x2000
    and $t1, $t0, $at
    bne $t1, $zero, 5f
     nop
    lb $t2, 0x13($v1)
    nop
    beq $t2, $zero, 5f
     nop
    lw $a2, 0x1C($v1)
    lw $a0, 0x0($s5)
    nop
    subu $s1, $a2, $a0
    bgez $s1, 2f
     slt $at, $s1, $s4
    subu $s1, $zero, $s1
    slt $at, $s1, $s4
2:
    beq $at, $zero, 5f
     nop
    lw $t3, 0x5C($v1)
    lw $t4, 0x4($s5)
    nop
    subu $v0, $t3, $t4
    bgez $v0, 3f
     slt $at, $v0, $s4
    subu $v0, $zero, $v0
    slt $at, $v0, $s4
3:
    beq $at, $zero, 5f
     nop
    lw $a3, 0x24($v1)
    lw $a1, 0x8($s5)
    nop
    subu $s0, $a3, $a1
    bgez $s0, 4f
     slt $at, $s0, $s4
    subu $s0, $zero, $s0
    slt $at, $s0, $s4
4:
    beq $at, $zero, 5f
     nop
    jal DirectionBetween
     nop
    lh $t6, 0x9A($sp)
    sll $s3, $v0, 16
    subu $t9, $v0, $t6
    addiu $t0, $t9, 0x380
    andi $t1, $t0, 0xFFF
    sll $t2, $t1, 16
    sra $t3, $t2, 16
    sra $t5, $s3, 16
    slti $at, $t3, 0x700
    beq $at, $zero, 5f
     move $s3, $t5
    sra $a2, $s1, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $s1, 0x44($sp)
    move $a1, $s1
    jal __ll_mul
     move $a3, $s1
    sra $a2, $s0, 31
    sw $a2, 0x40($sp)
    move $a0, $a2
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    sw $s0, 0x44($sp)
    move $a1, $s0
    jal __ll_mul
     move $a3, $s0
    lw $t3, 0x64($sp)
    lw $t2, 0x60($sp)
    addu $a1, $v1, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t2
    slt $at, $v0, $s4
    beq $at, $zero, 5f
     slt $at, $v0, $s6
    beq $at, $zero, 5f
     nop
    lw $t4, 0xA0($sp)
    move $s7, $s2
    move $s6, $v0
    sh $s3, 0x0($t4)
5:
    addiu $s2, $s2, 0x1
    li $at, 0x4
    bne $s2, $at, 1b
     nop
    lw $ra, 0x3C($sp)
    move $v0, $s7
    lw $s7, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80049664 ShotPlainDraw
# WHAT IT DOES: Draws the plain shot.
# HOW: A flat square turned to the eye. The matrix is made once a frame, by the
#   first view that is near enough.
# Entry: the shot. Exit: nothing.
.section .text.ShotPlainDraw, "ax", @progbits
.globl ShotPlainDraw
ShotPlainDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x90
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x40($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x90($sp)
    lw $a1, 0x90($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lb $t8, 0x40($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x40($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x6C
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x18($a1)
    nop
    sw $t8, 0x80($sp)
    lw $t6, 0x1C($a1)
    nop
    sw $t6, 0x84($sp)
    lw $t9, 0x20($a1)
    sw $a1, 0x90($sp)
    jal MatrixMake
     sw $t9, 0x88($sp)
    lw $a1, 0x90($sp)
    nop
    sw $v0, 0x24($a1)
2:
    lw $t7, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x30($a1)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703F800
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF800
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400200
    ori $t6, $t6, 0x200
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x3                         # 0x0003C03C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC03C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x34($a1)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t7, 0x24($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, %hi(shot_square)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x103F
    addiu $t6, $t6, %lo(shot_square)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x90
    jr $ra
     nop

# @routine 800499A4 ShotPlainFly
# WHAT IT DOES: Moves the plain shot and hits the rider in its way,
#   who is thrown into a slide.
# HOW: Turns towards the nearest rider ahead by up to 28 a frame, keeps 10 units
#   over the ground, and ends at a wall, at a rider or when its time is up.
# Entry: the shot. Exit: hit_by of the rider hit is the owner; attack_coming of the one it seeks
#   is 1, so that he can guard himself.
.section .text.ShotPlainFly, "ax", @progbits
.globl ShotPlainFly
ShotPlainFly:
    addiu $sp, $sp, -0x80
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x24($sp)
    move $s1, $a0
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    bne $t6, $zero, 10f
     sw $s0, 0x20($sp)
    addiu $s2, $a0, 0x18
    lh $a2, 0x3C($s1)
    lh $a3, 0x10($s1)
    addiu $t7, $sp, 0x5E
    sw $t7, 0x10($sp)
    move $a0, $s2
    jal ShotSeek
     lui $a1, 0x160                       # 0x01600000
    sh $v0, 0x3A($s1)
    lh $a0, 0x3A($s1)
    li $at, -0x1
    beq $a0, $at, 4f
     sll $t9, $a0, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 5
    addu $t9, $t9, $a0
    sll $t9, $t9, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 2
    lui $at, %hi(riders+0x51A)
    addu $at, $at, $t9
    li $t8, 0x1
    sb $t8, %lo(riders+0x51A)($at)
    lh $t2, 0x3C($s1)
    lh $t1, 0x5E($sp)
    nop
    subu $t3, $t1, $t2
    andi $t4, $t3, 0xFFF
    sll $t5, $t4, 16
    sra $t6, $t5, 16
    slti $at, $t6, 0x801
    bne $at, $zero, 1f
     sh $t4, 0x5E($sp)
    addiu $t2, $t4, -0x1000
    sh $t2, 0x5E($sp)
1:
    lh $v0, 0x5E($sp)
    nop
    slti $at, $v0, 0x1D
    bne $at, $zero, 2f
     slti $at, $v0, -0x1C
    li $v0, 0x1C
    slti $at, $v0, -0x1C
2:
    beq $at, $zero, 3f
     sh $v0, 0x5E($sp)
    li $v0, -0x1C
    sh $v0, 0x5E($sp)
3:
    lh $t3, 0x3C($s1)
    lh $t5, 0x5E($sp)
    nop
    addu $t6, $t3, $t5
    sh $t6, 0x3C($s1)
4:
    lh $a0, 0x3C($s1)
    jal Sine
     nop
    lh $a0, 0x3C($s1)
    jal Cosine
     move $s0, $v0
    sw $v0, 0x74($sp)
    lw $a3, 0x28($s1)
    move $a1, $s0
    sra $a0, $s0, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a1, 0x74($sp)
    lw $a3, 0x28($s1)
    move $s0, $v1
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t0, 0x1C($s1)
    nop
    sw $t0, 0x64($sp)
    lw $t9, 0x18($s1)
    lw $t2, 0x2C($s1)
    lw $t5, 0x20($s1)
    lh $a0, 0x3E($s1)
    addu $a1, $t9, $s0
    addu $t3, $t0, $t2
    addu $a2, $t5, $v1
    sw $a1, 0x18($s1)
    sw $t3, 0x1C($s1)
    jal GroundCellFind
     sw $a2, 0x20($s1)
    sh $v0, 0x3E($s1)
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    jal GroundHeight
     nop
    lw $t0, 0x1C($s1)
    lui $at, 0xA                         # 0x000A0000
    addu $a0, $v0, $at
    slt $at, $t0, $a0
    beq $at, $zero, 5f
     lui $a3, 0x2                         # 0x00020000
    sw $a0, 0x1C($s1)
    move $t0, $a0
5:
    lw $t7, 0x64($sp)
    lui $at, 0xFFFE                      # 0xFFFE0000
    subu $t8, $t0, $t7
    addu $t9, $t8, $at
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    sw $t9, 0x2C($s1)
    addiu $t1, $sp, 0x6C
    addiu $t2, $sp, 0x68
    sw $t2, 0x14($sp)
    jal GroundWallsPush
     sw $t1, 0x10($sp)
    lw $t3, 0x6C($sp)
    lw $t5, 0x68($sp)
    bne $t3, $zero, 6f
     move $s0, $zero
    beq $t5, $zero, 7f
     nop
6:
    sh $zero, 0x38($s1)
    lw $t4, 0x6C($sp)
    lw $t6, 0x18($s1)
    lw $t8, 0x20($s1)
    addu $t7, $t6, $t4
    sw $t7, 0x18($s1)
    lw $t9, 0x68($sp)
    nop
    addu $t1, $t8, $t9
    sw $t1, 0x20($s1)
7:
    lhu $t2, 0x10($s1)
    move $a0, $s2
    beq $s0, $t2, 8f
     lui $a1, 0x3                         # 0x00030000
    sll $a3, $s0, 16
    sra $t3, $a3, 16
    move $a3, $t3
    jal TouchBallRider
     li $a2, 0x8
    beq $v0, $zero, 8f
     sll $t6, $s0, 2
    subu $t6, $t6, $s0
    sll $t6, $t6, 5
    addu $t6, $t6, $s0
    sll $t6, $t6, 2
    subu $t6, $t6, $s0
    lhu $t5, 0x10($s1)
    sll $t6, $t6, 2
    lui $at, %hi(riders+0x2D2)
    addu $at, $at, $t6
    sh $t5, %lo(riders+0x2D2)($at)
    sh $zero, 0x38($s1)
    li $s0, 0x4
8:
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x4
    bne $at, $zero, 7b
     nop
    lh $v0, 0x38($s1)
    move $a3, $zero
    bne $v0, $zero, 9f
     addiu $t4, $v0, -0x1
    li $a0, 0xA
    move $a1, $s2
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal HitBurstMakeAtPlace
     li $a3, 0x2
    jal ObjectFree
     move $a0, $s1
    b 11f
     lw $ra, 0x2C($sp)
9:
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal ShotTrailMake
     sh $t4, 0x38($s1)
10:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(ShotPlainDraw)
    addiu $a1, $a1, %lo(ShotPlainDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s1
    lw $ra, 0x2C($sp)
11:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 80049CE0 ShotPlainInit
# WHAT IT DOES: Starts the plain shot.
# HOW: The rider's body gives the way it rises and the place it starts from, 40
#   units up and 16 ahead, or behind when he rides tail first; his own rise is
#   added. Then it takes its first step.
# Entry: the shot; arg is the rider who fires. Exit: nothing.
.section .text.ShotPlainInit, "ax", @progbits
.globl ShotPlainInit
ShotPlainInit:
    addiu $sp, $sp, -0x68
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0x12C
    li $t7, -0x1
    lui $t8, 0x13                        # 0x00130000
    sh $t6, 0x38($a0)
    sh $t7, 0x3A($a0)
    sw $t8, 0x28($a0)
    li $t9, 0x1000
    sw $zero, 0x60($sp)
    sw $zero, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t1, 0x10($a0)
    lui $t3, %hi(riders)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addiu $t3, $t3, %lo(riders)
    addu $v0, $t2, $t3
    lw $t4, 0x2FC($v0)
    move $s0, $a0
    andi $t5, $t4, 0x400
    beq $t5, $zero, 1f
     addiu $a1, $sp, 0x58
    li $t6, -0x1000
    sw $t6, 0x58($sp)
    lhu $t7, 0x10($a0)
    nop
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $v0, $t8, $t3
1:
    addiu $a0, $v0, 0x94
    jal TurnPoint
     addiu $a2, $sp, 0x4C
    lw $a3, 0x4C($sp)
    nop
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x54($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    beq $v0, $zero, 2f
     nop
    lw $a1, 0x28($s0)
    lw $a3, 0x50($sp)
    sw $v0, 0x48($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x48($sp)
    move $a0, $v0
    move $a1, $v1
    jal __ll_div
     sra $a2, $a3, 31
    lw $a0, 0x28($s0)
    sw $v1, 0x2C($s0)
    b 3f
     subu $a0, $zero, $a0
2:
    lw $a0, 0x28($s0)
    nop
    subu $a0, $zero, $a0
    sw $a0, 0x2C($s0)
3:
    lhu $t3, 0x10($s0)
    li $a3, 0x60C
    multu $t3, $a3
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    lw $t4, 0x2C($s0)
    lui $t8, 0x28                        # 0x00280000
    lui $t9, 0x10                        # 0x00100000
    addiu $a1, $sp, 0x58
    addiu $a2, $s0, 0x18
    mflo $t1
    addu $v0, $v1, $t1
    lw $t5, 0x44($v0)
    sw $a0, 0x28($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x2C($s0)
    lh $t7, 0x2EC($v0)
    lui $t5, 0xFFF0                      # 0xFFF00000
    sh $t7, 0x3C($s0)
    sw $zero, 0x60($sp)
    sw $t8, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t2, 0x10($s0)
    nop
    multu $t2, $a3
    mflo $t3
    addu $v0, $v1, $t3
    lw $t1, 0x2FC($v0)
    nop
    andi $t4, $t1, 0x400
    beq $t4, $zero, 4f
     nop
    sw $t5, 0x58($sp)
    lhu $t8, 0x10($s0)
    lh $t6, 0x3C($s0)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t7, $t6, 0x800
    sh $t7, 0x3C($s0)
    addu $v0, $v1, $t9
4:
    jal TurnPoint
     addiu $a0, $v0, 0x94
    lhu $t2, 0x10($s0)
    lui $t1, %hi(riders)
    sll $t3, $t2, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 5
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 2
    addiu $t1, $t1, %lo(riders)
    addu $v0, $t3, $t1
    lw $t5, 0xA8($v0)
    lw $t4, 0x18($s0)
    lw $t7, 0x1C($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x18($s0)
    lw $t8, 0xAC($v0)
    lw $t2, 0x20($s0)
    addu $t9, $t7, $t8
    sw $t9, 0x1C($s0)
    lw $t3, 0xB0($v0)
    lui $a0, %hi(loaded_blocks+0x3C)
    addu $t1, $t2, $t3
    sw $t1, 0x20($s0)
    lh $t4, 0x502($v0)
    nop
    sh $t4, 0x3E($s0)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    move $a1, $zero
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    jal ShotPlainFly
     move $a0, $s0
    lui $a1, %hi(ShotPlainFly)
    addiu $a1, $a1, %lo(ShotPlainFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 80049FB4 ShotIceDraw
# WHAT IT DOES: Draws the freezing shot.
# HOW: As ShotPlainDraw.
# Entry: the shot. Exit: nothing.
.section .text.ShotIceDraw, "ax", @progbits
.globl ShotIceDraw
ShotIceDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x90
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x40($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x90($sp)
    lw $a1, 0x90($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lb $t8, 0x40($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x40($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x6C
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x18($a1)
    nop
    sw $t8, 0x80($sp)
    lw $t6, 0x1C($a1)
    nop
    sw $t6, 0x84($sp)
    lw $t9, 0x20($a1)
    sw $a1, 0x90($sp)
    jal MatrixMake
     sw $t9, 0x88($sp)
    lw $a1, 0x90($sp)
    nop
    sw $v0, 0x24($a1)
2:
    lw $t7, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x30($a1)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703F800
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF800
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400200
    ori $t6, $t6, 0x200
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x3                         # 0x0003C03C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC03C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x34($a1)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t7, 0x24($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, %hi(shot_square)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x103F
    addiu $t6, $t6, %lo(shot_square)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x90
    jr $ra
     nop

# @routine 8004A2F4 ShotIceFly
# WHAT IT DOES: Moves the freezing shot and hits the rider in its way,
#   who is frozen.
# HOW: As ShotPlainFly, turning by up to 24. When it hits a rider the burst makes
#   no sound of its own.
# Entry: the shot. Exit: hit_by of the rider hit is the owner; attack_coming of the one it seeks
#   is 1, so that he can guard himself.
.section .text.ShotIceFly, "ax", @progbits
.globl ShotIceFly
ShotIceFly:
    addiu $sp, $sp, -0x80
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x24($sp)
    move $s1, $a0
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    bne $t6, $zero, 11f
     sw $s0, 0x20($sp)
    addiu $s2, $a0, 0x18
    lh $a2, 0x3C($s1)
    lh $a3, 0x10($s1)
    addiu $t7, $sp, 0x5E
    sw $t7, 0x10($sp)
    move $a0, $s2
    jal ShotSeek
     lui $a1, 0xE0                        # 0x00E00000
    sh $v0, 0x3A($s1)
    lh $a0, 0x3A($s1)
    li $at, -0x1
    beq $a0, $at, 4f
     sll $t9, $a0, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 5
    addu $t9, $t9, $a0
    sll $t9, $t9, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 2
    lui $at, %hi(riders+0x51A)
    addu $at, $at, $t9
    li $t8, 0x1
    sb $t8, %lo(riders+0x51A)($at)
    lh $t2, 0x3C($s1)
    lh $t1, 0x5E($sp)
    nop
    subu $t3, $t1, $t2
    andi $t4, $t3, 0xFFF
    sll $t5, $t4, 16
    sra $t6, $t5, 16
    slti $at, $t6, 0x801
    bne $at, $zero, 1f
     sh $t4, 0x5E($sp)
    addiu $t2, $t4, -0x1000
    sh $t2, 0x5E($sp)
1:
    lh $v0, 0x5E($sp)
    nop
    slti $at, $v0, 0x19
    bne $at, $zero, 2f
     slti $at, $v0, -0x18
    li $v0, 0x18
    slti $at, $v0, -0x18
2:
    beq $at, $zero, 3f
     sh $v0, 0x5E($sp)
    li $v0, -0x18
    sh $v0, 0x5E($sp)
3:
    lh $t3, 0x3C($s1)
    lh $t5, 0x5E($sp)
    nop
    addu $t6, $t3, $t5
    sh $t6, 0x3C($s1)
4:
    lh $a0, 0x3C($s1)
    jal Sine
     nop
    lh $a0, 0x3C($s1)
    jal Cosine
     move $s0, $v0
    sw $v0, 0x74($sp)
    lw $a3, 0x28($s1)
    move $a1, $s0
    sra $a0, $s0, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a1, 0x74($sp)
    lw $a3, 0x28($s1)
    move $s0, $v1
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t0, 0x1C($s1)
    nop
    sw $t0, 0x64($sp)
    lw $t9, 0x18($s1)
    lw $t2, 0x2C($s1)
    lw $t5, 0x20($s1)
    lh $a0, 0x3E($s1)
    addu $a1, $t9, $s0
    addu $t3, $t0, $t2
    addu $a2, $t5, $v1
    sw $a1, 0x18($s1)
    sw $t3, 0x1C($s1)
    jal GroundCellFind
     sw $a2, 0x20($s1)
    sh $v0, 0x3E($s1)
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    jal GroundHeight
     nop
    lw $t0, 0x1C($s1)
    lui $at, 0xA                         # 0x000A0000
    addu $a0, $v0, $at
    slt $at, $t0, $a0
    beq $at, $zero, 5f
     lui $a3, 0x2                         # 0x00020000
    sw $a0, 0x1C($s1)
    move $t0, $a0
5:
    lw $t7, 0x64($sp)
    lui $at, 0xFFFE                      # 0xFFFE0000
    subu $t8, $t0, $t7
    addu $t9, $t8, $at
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    sw $t9, 0x2C($s1)
    addiu $t1, $sp, 0x6C
    addiu $t2, $sp, 0x68
    sw $t2, 0x14($sp)
    jal GroundWallsPush
     sw $t1, 0x10($sp)
    lw $t3, 0x6C($sp)
    move $t0, $zero
    bne $t3, $zero, 6f
     move $s0, $zero
    lw $t5, 0x68($sp)
    nop
    beq $t5, $zero, 7f
     nop
6:
    sh $zero, 0x38($s1)
    lw $t4, 0x6C($sp)
    lw $t6, 0x18($s1)
    lw $t8, 0x20($s1)
    addu $t7, $t6, $t4
    sw $t7, 0x18($s1)
    lw $t9, 0x68($sp)
    nop
    addu $t1, $t8, $t9
    sw $t1, 0x20($s1)
7:
    lhu $t2, 0x10($s1)
    move $a0, $s2
    beq $s0, $t2, 8f
     lui $a1, 0x3                         # 0x00030000
    sll $a3, $s0, 16
    sra $t3, $a3, 16
    move $a3, $t3
    li $a2, 0x10
    jal TouchBallRider
     sw $t0, 0x54($sp)
    lw $t0, 0x54($sp)
    beq $v0, $zero, 8f
     sll $t6, $s0, 2
    subu $t6, $t6, $s0
    sll $t6, $t6, 5
    addu $t6, $t6, $s0
    sll $t6, $t6, 2
    subu $t6, $t6, $s0
    lhu $t5, 0x10($s1)
    sll $t6, $t6, 2
    lui $at, %hi(riders+0x2D2)
    addu $at, $at, $t6
    sh $t5, %lo(riders+0x2D2)($at)
    li $t0, 0x1
    sh $zero, 0x38($s1)
    li $s0, 0x4
8:
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x4
    bne $at, $zero, 7b
     nop
    lh $v0, 0x38($s1)
    li $a3, 0x2
    bne $v0, $zero, 10f
     addiu $t4, $v0, -0x1
    bne $t0, $zero, 9f
     li $a0, 0xA
    move $a1, $s2
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
9:
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal HitBurstMakeAtPlace
     li $a3, 0x2
    jal ObjectFree
     move $a0, $s1
    b 12f
     lw $ra, 0x2C($sp)
10:
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal ShotTrailMake
     sh $t4, 0x38($s1)
11:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(ShotIceDraw)
    addiu $a1, $a1, %lo(ShotIceDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s1
    lw $ra, 0x2C($sp)
12:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 8004A648 ShotIceInit
# WHAT IT DOES: Starts the freezing shot.
# HOW: As ShotPlainInit.
# Entry: the shot; arg is the rider who fires. Exit: nothing.
.section .text.ShotIceInit, "ax", @progbits
.globl ShotIceInit
ShotIceInit:
    addiu $sp, $sp, -0x68
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0x12C
    li $t7, -0x1
    lui $t8, 0x15                        # 0x00150000
    sh $t6, 0x38($a0)
    sh $t7, 0x3A($a0)
    sw $t8, 0x28($a0)
    li $t9, 0x1000
    sw $zero, 0x60($sp)
    sw $zero, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t1, 0x10($a0)
    lui $t3, %hi(riders)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addiu $t3, $t3, %lo(riders)
    addu $v0, $t2, $t3
    lw $t4, 0x2FC($v0)
    move $s0, $a0
    andi $t5, $t4, 0x400
    beq $t5, $zero, 1f
     addiu $a1, $sp, 0x58
    li $t6, -0x1000
    sw $t6, 0x58($sp)
    lhu $t7, 0x10($a0)
    nop
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $v0, $t8, $t3
1:
    addiu $a0, $v0, 0x94
    jal TurnPoint
     addiu $a2, $sp, 0x4C
    lw $a3, 0x4C($sp)
    nop
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x54($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    beq $v0, $zero, 2f
     nop
    lw $a1, 0x28($s0)
    lw $a3, 0x50($sp)
    sw $v0, 0x48($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x48($sp)
    move $a0, $v0
    move $a1, $v1
    jal __ll_div
     sra $a2, $a3, 31
    lw $a0, 0x28($s0)
    sw $v1, 0x2C($s0)
    b 3f
     subu $a0, $zero, $a0
2:
    lw $a0, 0x28($s0)
    nop
    subu $a0, $zero, $a0
    sw $a0, 0x2C($s0)
3:
    lhu $t3, 0x10($s0)
    li $a3, 0x60C
    multu $t3, $a3
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    lw $t4, 0x2C($s0)
    lui $t8, 0x28                        # 0x00280000
    lui $t9, 0x10                        # 0x00100000
    addiu $a1, $sp, 0x58
    addiu $a2, $s0, 0x18
    mflo $t1
    addu $v0, $v1, $t1
    lw $t5, 0x44($v0)
    sw $a0, 0x28($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x2C($s0)
    lh $t7, 0x2EC($v0)
    lui $t5, 0xFFF0                      # 0xFFF00000
    sh $t7, 0x3C($s0)
    sw $zero, 0x60($sp)
    sw $t8, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t2, 0x10($s0)
    nop
    multu $t2, $a3
    mflo $t3
    addu $v0, $v1, $t3
    lw $t1, 0x2FC($v0)
    nop
    andi $t4, $t1, 0x400
    beq $t4, $zero, 4f
     nop
    sw $t5, 0x58($sp)
    lhu $t8, 0x10($s0)
    lh $t6, 0x3C($s0)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t7, $t6, 0x800
    sh $t7, 0x3C($s0)
    addu $v0, $v1, $t9
4:
    jal TurnPoint
     addiu $a0, $v0, 0x94
    lhu $t2, 0x10($s0)
    lui $t1, %hi(riders)
    sll $t3, $t2, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 5
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 2
    addiu $t1, $t1, %lo(riders)
    addu $v0, $t3, $t1
    lw $t5, 0xA8($v0)
    lw $t4, 0x18($s0)
    lw $t7, 0x1C($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x18($s0)
    lw $t8, 0xAC($v0)
    lw $t2, 0x20($s0)
    addu $t9, $t7, $t8
    sw $t9, 0x1C($s0)
    lw $t3, 0xB0($v0)
    lui $a0, %hi(loaded_blocks+0x3C)
    addu $t1, $t2, $t3
    sw $t1, 0x20($s0)
    lh $t4, 0x502($v0)
    nop
    sh $t4, 0x3E($s0)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x2
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    jal ShotIceFly
     move $a0, $s0
    lui $a1, %hi(ShotIceFly)
    addiu $a1, $a1, %lo(ShotIceFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8004A91C ShotSnowmanDraw
# WHAT IT DOES: Draws the snowman shot.
# HOW: As ShotPlainDraw.
# Entry: the shot. Exit: nothing.
.section .text.ShotSnowmanDraw, "ax", @progbits
.globl ShotSnowmanDraw
ShotSnowmanDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x40($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x88($sp)
    lw $a1, 0x88($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lb $t8, 0x40($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x40($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x64
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x18($a1)
    nop
    sw $t8, 0x78($sp)
    lw $t6, 0x1C($a1)
    nop
    sw $t6, 0x7C($sp)
    lw $t9, 0x20($a1)
    sw $a1, 0x88($sp)
    jal MatrixMake
     sw $t9, 0x80($sp)
    lw $a1, 0x88($sp)
    nop
    sw $v0, 0x24($a1)
2:
    lw $t7, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x30($a1)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703F800
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF800
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400200
    ori $t6, $t6, 0x200
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x3                         # 0x0003C03C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC03C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x34($a1)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t7, 0x24($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, %hi(shot_square)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x103F
    addiu $t6, $t6, %lo(shot_square)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x88
    jr $ra
     nop

# @routine 8004AC5C ShotSnowmanFly
# WHAT IT DOES: Moves the snowman shot and hits the rider in its way,
#   who becomes a snowman.
# HOW: As ShotPlainFly, but it bounces off the walls, and once it has 74 frames
#   left it hits its owner as well.
# Entry: the shot. Exit: hit_by of the rider hit is the owner; attack_coming of the one it seeks
#   is 1, so that he can guard himself.
.section .text.ShotSnowmanFly, "ax", @progbits
.globl ShotSnowmanFly
ShotSnowmanFly:
    addiu $sp, $sp, -0x88
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x2C($sp)
    move $s1, $a0
    sw $ra, 0x34($sp)
    sw $s2, 0x30($sp)
    bne $t6, $zero, 11f
     sw $s0, 0x28($sp)
    addiu $s2, $a0, 0x18
    lh $a2, 0x3C($s1)
    lh $a3, 0x10($s1)
    addiu $t7, $sp, 0x66
    sw $t7, 0x10($sp)
    move $a0, $s2
    jal ShotSeek
     lui $a1, 0x60                        # 0x00600000
    sh $v0, 0x3A($s1)
    lh $a0, 0x3A($s1)
    li $at, -0x1
    beq $a0, $at, 4f
     sll $t9, $a0, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 5
    addu $t9, $t9, $a0
    sll $t9, $t9, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 2
    lui $at, %hi(riders+0x51A)
    addu $at, $at, $t9
    li $t8, 0x1
    sb $t8, %lo(riders+0x51A)($at)
    lh $t2, 0x3C($s1)
    lh $t1, 0x66($sp)
    nop
    subu $t3, $t1, $t2
    andi $t4, $t3, 0xFFF
    sll $t5, $t4, 16
    sra $t6, $t5, 16
    slti $at, $t6, 0x801
    bne $at, $zero, 1f
     sh $t4, 0x66($sp)
    addiu $t2, $t4, -0x1000
    sh $t2, 0x66($sp)
1:
    lh $v0, 0x66($sp)
    nop
    slti $at, $v0, 0x1D
    bne $at, $zero, 2f
     slti $at, $v0, -0x1C
    li $v0, 0x1C
    slti $at, $v0, -0x1C
2:
    beq $at, $zero, 3f
     sh $v0, 0x66($sp)
    li $v0, -0x1C
    sh $v0, 0x66($sp)
3:
    lh $t3, 0x3C($s1)
    lh $t5, 0x66($sp)
    nop
    addu $t6, $t3, $t5
    sh $t6, 0x3C($s1)
4:
    lh $a0, 0x3C($s1)
    jal Sine
     nop
    lh $a0, 0x3C($s1)
    jal Cosine
     move $s0, $v0
    sw $v0, 0x7C($sp)
    lw $a3, 0x28($s1)
    move $a1, $s0
    sra $a0, $s0, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x54($sp)
    lw $a3, 0x28($s1)
    lw $a1, 0x7C($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x5C($sp)
    lw $s0, 0x1C($s1)
    lw $t2, 0x18($s1)
    lw $t3, 0x54($sp)
    lw $t6, 0x2C($s1)
    addu $a1, $t2, $t3
    addu $t4, $s0, $t6
    sw $a1, 0x18($s1)
    sw $t4, 0x1C($s1)
    lw $t8, 0x5C($sp)
    lw $t7, 0x20($s1)
    lh $a0, 0x3E($s1)
    addu $a2, $t7, $t8
    jal GroundCellFind
     sw $a2, 0x20($s1)
    sh $v0, 0x3E($s1)
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    jal GroundHeight
     nop
    lw $t0, 0x1C($s1)
    lui $at, 0xA                         # 0x000A0000
    addu $a0, $v0, $at
    slt $at, $t0, $a0
    beq $at, $zero, 5f
     lui $a3, 0x2                         # 0x00020000
    sw $a0, 0x1C($s1)
    move $t0, $a0
5:
    subu $t1, $t0, $s0
    lui $at, 0xFFFE                      # 0xFFFE0000
    addu $t2, $t1, $at
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    sw $t2, 0x2C($s1)
    addiu $t3, $sp, 0x74
    addiu $t5, $sp, 0x70
    addiu $t6, $sp, 0x54
    addiu $t4, $sp, 0x5C
    sw $t4, 0x1C($sp)
    sw $t6, 0x18($sp)
    sw $t5, 0x14($sp)
    jal GroundWallsPushSpeed
     sw $t3, 0x10($sp)
    lw $t7, 0x74($sp)
    lw $t8, 0x70($sp)
    bne $t7, $zero, 6f
     nop
    beq $t8, $zero, 7f
     move $s0, $zero
6:
    sw $zero, 0x2C($s1)
    lw $t1, 0x74($sp)
    lw $t9, 0x18($s1)
    lw $t3, 0x20($s1)
    addu $t2, $t9, $t1
    sw $t2, 0x18($s1)
    lw $t5, 0x70($sp)
    nop
    addu $t6, $t3, $t5
    sw $t6, 0x20($s1)
    lw $a1, 0x5C($sp)
    lw $a0, 0x54($sp)
    jal DirectionOfLine
     nop
    sh $v0, 0x3C($s1)
    li $a0, 0x11
    move $a1, $s2
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    move $s0, $zero
7:
    lhu $t4, 0x10($s1)
    move $a0, $s2
    bne $s0, $t4, 8f
     lui $a1, 0x3                         # 0x00030000
    lh $t7, 0x38($s1)
    nop
    slti $at, $t7, 0x4B
    beq $at, $zero, 9f
8:
     sll $a3, $s0, 16
    sra $t8, $a3, 16
    move $a3, $t8
    jal TouchBallRider
     li $a2, 0x40
    beq $v0, $zero, 9f
     sll $t1, $s0, 2
    subu $t1, $t1, $s0
    sll $t1, $t1, 5
    addu $t1, $t1, $s0
    sll $t1, $t1, 2
    subu $t1, $t1, $s0
    lhu $t9, 0x10($s1)
    sll $t1, $t1, 2
    lui $at, %hi(riders+0x2D2)
    addu $at, $at, $t1
    sh $t9, %lo(riders+0x2D2)($at)
    sh $zero, 0x38($s1)
    li $s0, 0x4
9:
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x4
    bne $at, $zero, 7b
     nop
    lh $v0, 0x38($s1)
    li $a3, 0x3
    bne $v0, $zero, 10f
     addiu $t2, $v0, -0x1
    li $a0, 0xA
    move $a1, $s2
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal HitBurstMakeAtPlace
     li $a3, 0x2
    jal ObjectFree
     move $a0, $s1
    b 12f
     lw $ra, 0x34($sp)
10:
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal ShotTrailMake
     sh $t2, 0x38($s1)
11:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(ShotSnowmanDraw)
    addiu $a1, $a1, %lo(ShotSnowmanDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s1
    lw $ra, 0x34($sp)
12:
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8004AFE4 ShotSnowmanInit
# WHAT IT DOES: Starts the snowman shot.
# HOW: As ShotPlainInit.
# Entry: the shot; arg is the rider who fires. Exit: nothing.
.section .text.ShotSnowmanInit, "ax", @progbits
.globl ShotSnowmanInit
ShotSnowmanInit:
    addiu $sp, $sp, -0x68
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0xB4
    li $t7, -0x1
    lui $t8, 0x17                        # 0x00170000
    sh $t6, 0x38($a0)
    sh $t7, 0x3A($a0)
    sw $t8, 0x28($a0)
    li $t9, 0x1000
    sw $zero, 0x60($sp)
    sw $zero, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t1, 0x10($a0)
    lui $t3, %hi(riders)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addiu $t3, $t3, %lo(riders)
    addu $v0, $t2, $t3
    lw $t4, 0x2FC($v0)
    move $s0, $a0
    andi $t5, $t4, 0x400
    beq $t5, $zero, 1f
     addiu $a1, $sp, 0x58
    li $t6, -0x1000
    sw $t6, 0x58($sp)
    lhu $t7, 0x10($a0)
    nop
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $v0, $t8, $t3
1:
    addiu $a0, $v0, 0x94
    jal TurnPoint
     addiu $a2, $sp, 0x4C
    lw $a3, 0x4C($sp)
    nop
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x54($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    beq $v0, $zero, 2f
     nop
    lw $a1, 0x28($s0)
    lw $a3, 0x50($sp)
    sw $v0, 0x48($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x48($sp)
    move $a0, $v0
    move $a1, $v1
    jal __ll_div
     sra $a2, $a3, 31
    lw $a0, 0x28($s0)
    sw $v1, 0x2C($s0)
    b 3f
     subu $a0, $zero, $a0
2:
    lw $a0, 0x28($s0)
    nop
    subu $a0, $zero, $a0
    sw $a0, 0x2C($s0)
3:
    lhu $t3, 0x10($s0)
    li $a3, 0x60C
    multu $t3, $a3
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    lw $t4, 0x2C($s0)
    lui $t8, 0x28                        # 0x00280000
    lui $t9, 0x10                        # 0x00100000
    addiu $a1, $sp, 0x58
    addiu $a2, $s0, 0x18
    mflo $t1
    addu $v0, $v1, $t1
    lw $t5, 0x44($v0)
    sw $a0, 0x28($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x2C($s0)
    lh $t7, 0x2EC($v0)
    lui $t5, 0xFFF0                      # 0xFFF00000
    sh $t7, 0x3C($s0)
    sw $zero, 0x60($sp)
    sw $t8, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t2, 0x10($s0)
    nop
    multu $t2, $a3
    mflo $t3
    addu $v0, $v1, $t3
    lw $t1, 0x2FC($v0)
    nop
    andi $t4, $t1, 0x400
    beq $t4, $zero, 4f
     nop
    sw $t5, 0x58($sp)
    lhu $t8, 0x10($s0)
    lh $t6, 0x3C($s0)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t7, $t6, 0x800
    sh $t7, 0x3C($s0)
    addu $v0, $v1, $t9
4:
    jal TurnPoint
     addiu $a0, $v0, 0x94
    lhu $t2, 0x10($s0)
    lui $t1, %hi(riders)
    sll $t3, $t2, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 5
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 2
    addiu $t1, $t1, %lo(riders)
    addu $v0, $t3, $t1
    lw $t5, 0xA8($v0)
    lw $t4, 0x18($s0)
    lw $t7, 0x1C($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x18($s0)
    lw $t8, 0xAC($v0)
    lw $t2, 0x20($s0)
    addu $t9, $t7, $t8
    sw $t9, 0x1C($s0)
    lw $t3, 0xB0($v0)
    lui $a0, %hi(loaded_blocks+0x3C)
    addu $t1, $t2, $t3
    sw $t1, 0x20($s0)
    lh $t4, 0x502($v0)
    nop
    sh $t4, 0x3E($s0)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x3
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    jal ShotSnowmanFly
     move $a0, $s0
    lui $a1, %hi(ShotSnowmanFly)
    addiu $a1, $a1, %lo(ShotSnowmanFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8004B2B8 SnowballDraw
# WHAT IT DOES: Draws the snowman's snowball.
# HOW: As ShotPlainDraw.
# Entry: the snowball. Exit: nothing.
.section .text.SnowballDraw, "ax", @progbits
.globl SnowballDraw
SnowballDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x40($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x88($sp)
    lw $a1, 0x88($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lb $t8, 0x40($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x40($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x64
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x18($a1)
    nop
    sw $t8, 0x78($sp)
    lw $t6, 0x1C($a1)
    nop
    sw $t6, 0x7C($sp)
    lw $t9, 0x20($a1)
    sw $a1, 0x88($sp)
    jal MatrixMake
     sw $t9, 0x80($sp)
    lw $a1, 0x88($sp)
    nop
    sw $v0, 0x24($a1)
2:
    lw $t7, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x30($a1)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703F800
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF800
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400200
    ori $t6, $t6, 0x200
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x3                         # 0x0003C03C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC03C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x34($a1)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t7, 0x24($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, %hi(shot_square)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x103F
    addiu $t6, $t6, %lo(shot_square)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x88
    jr $ra
     nop

# @routine 8004B5F8 SnowballFly
# WHAT IT DOES: Moves the snowman's snowball and hits whoever is in its way.
# HOW: Straight on, 10 units over the ground at the lowest. It bursts at a rider;
#   at a wall or when its time is up it is just gone.
# Entry: the snowball. Exit: nothing.
.section .text.SnowballFly, "ax", @progbits
.globl SnowballFly
SnowballFly:
    addiu $sp, $sp, -0x78
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x20($sp)
    move $s1, $a0
    sw $ra, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    bne $t6, $zero, 7f
     sw $s0, 0x1C($sp)
    lh $a0, 0x3C($a0)
    jal Sine
     nop
    lh $a0, 0x3C($s1)
    jal Cosine
     move $s0, $v0
    lw $a3, 0x28($s1)
    move $s2, $v0
    move $a1, $s0
    sra $a0, $s0, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a3, 0x28($s1)
    move $s0, $v1
    move $a1, $s2
    sra $a0, $s2, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $s2, 0x1C($s1)
    lw $t9, 0x18($s1)
    lw $t2, 0x2C($s1)
    lw $t4, 0x20($s1)
    lh $a0, 0x3E($s1)
    addu $a1, $t9, $s0
    addu $t3, $s2, $t2
    addu $a2, $t4, $v1
    sw $a1, 0x18($s1)
    sw $t3, 0x1C($s1)
    jal GroundCellFind
     sw $a2, 0x20($s1)
    sh $v0, 0x3E($s1)
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    jal GroundHeight
     nop
    lw $t0, 0x1C($s1)
    lui $at, 0xA                         # 0x000A0000
    addu $a0, $v0, $at
    slt $at, $t0, $a0
    beq $at, $zero, 1f
     lui $a3, 0x2                         # 0x00020000
    sw $a0, 0x1C($s1)
    move $t0, $a0
1:
    subu $t7, $t0, $s2
    lui $at, 0xFFFE                      # 0xFFFE0000
    addu $t8, $t7, $at
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    sw $t8, 0x2C($s1)
    addiu $t9, $sp, 0x64
    addiu $t1, $sp, 0x60
    sw $t1, 0x14($sp)
    jal GroundWallsPush
     sw $t9, 0x10($sp)
    lw $t2, 0x64($sp)
    move $s0, $zero
    bne $t2, $zero, 2f
     addiu $s2, $s1, 0x18
    lw $t3, 0x60($sp)
    nop
    beq $t3, $zero, 3f
     lui $s3, 0x3                         # 0x00030000
2:
    sh $zero, 0x38($s1)
    lw $t5, 0x64($sp)
    lw $t4, 0x18($s1)
    lw $t7, 0x20($s1)
    addu $t6, $t4, $t5
    sw $t6, 0x18($s1)
    lw $t8, 0x60($sp)
    nop
    addu $t9, $t7, $t8
    sw $t9, 0x20($s1)
    lui $s3, 0x3                         # 0x00030000
3:
    sll $a3, $s0, 16
4:
    sra $t1, $a3, 16
    move $a3, $t1
    move $a0, $s2
    move $a1, $s3
    jal TouchBallRider
     li $a2, 0x2000
    beq $v0, $zero, 5f
     li $a0, 0xA
    move $a1, $s2
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal HitBurstMakeAtPlace
     li $a3, 0x2
    sh $zero, 0x38($s1)
    li $s0, 0x4
5:
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x4
    bne $at, $zero, 4b
     sll $a3, $s0, 16
    lh $v0, 0x38($s1)
    li $a3, 0x3
    bne $v0, $zero, 6f
     addiu $t2, $v0, -0x1
    jal ObjectFree
     move $a0, $s1
    b 8f
     lw $ra, 0x2C($sp)
6:
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal ShotTrailMake
     sh $t2, 0x38($s1)
7:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(SnowballDraw)
    addiu $a1, $a1, %lo(SnowballDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s1
    lw $ra, 0x2C($sp)
8:
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8004B83C SnowballInit
# WHAT IT DOES: Starts the snowman's snowball.
# HOW: It lasts a second and does not turn. Its place and heading are there
#   already, from SnowballThrow.
# Entry: the snowball. Exit: nothing.
.section .text.SnowballInit, "ax", @progbits
.globl SnowballInit
SnowballInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    li $t6, 0x3C
    li $t7, -0x1
    lui $t8, 0xFFF0                      # 0xFFF00000
    move $s0, $a0
    sh $t6, 0x38($a0)
    sh $t7, 0x3A($a0)
    sw $t8, 0x28($a0)
    sw $zero, 0x2C($a0)
    lui $a0, %hi(loaded_blocks+0x3C)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x3
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    jal SnowballFly
     move $a0, $s0
    lui $a1, %hi(SnowballFly)
    addiu $a1, $a1, %lo(SnowballFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004B8B4 SnowballThrow
# WHAT IT DOES: Throws a snowman's snowball.
# HOW: Makes the object and fills in where it starts and where it goes; without
#   room for one nothing is thrown.
# Entry: the place, the part of the course it is over, the heading. Exit: nothing.
.section .text.SnowballThrow, "ax", @progbits
.globl SnowballThrow
SnowballThrow:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(SnowballInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(SnowballInit)
    li $a2, 0x1E
    jal ObjectMake
     move $a1, $zero
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x18($sp)
    nop
    sw $t6, 0x18($v0)
    lw $t7, 0x1C($sp)
    nop
    sw $t7, 0x1C($v0)
    lw $t8, 0x20($sp)
    nop
    sw $t8, 0x20($v0)
    lh $t9, 0x2A($sp)
    nop
    sh $t9, 0x3C($v0)
    lh $t0, 0x26($sp)
    nop
    sh $t0, 0x3E($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004B934 ShotBombDraw
# WHAT IT DOES: Draws the bomb.
# HOW: As ShotPlainDraw.
# Entry: the shot. Exit: nothing.
.section .text.ShotBombDraw, "ax", @progbits
.globl ShotBombDraw
ShotBombDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x40($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x88($sp)
    lw $a1, 0x88($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lb $t8, 0x40($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x40($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x64
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x18($a1)
    nop
    sw $t8, 0x78($sp)
    lw $t6, 0x1C($a1)
    nop
    sw $t6, 0x7C($sp)
    lw $t9, 0x20($a1)
    sw $a1, 0x88($sp)
    jal MatrixMake
     sw $t9, 0x80($sp)
    lw $a1, 0x88($sp)
    nop
    sw $v0, 0x24($a1)
2:
    lw $t7, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x30($a1)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703F800
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF800
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400200
    ori $t6, $t6, 0x200
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x3                         # 0x0003C03C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC03C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x34($a1)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t7, 0x24($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, %hi(shot_square)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x103F
    addiu $t6, $t6, %lo(shot_square)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x88
    jr $ra
     nop

# @routine 8004BC74 ShotBombFly
# WHAT IT DOES: Moves the bomb and hits the rider in its way,
#   who is blown up.
# HOW: As ShotPlainFly, turning by up to 16. It ends in a blast, which tells the
#   riders it hits whose it was.
# Entry: the shot. Exit: hit_by of a rider it touches is the owner; attack_coming of the one it
#   seeks is 1.
.section .text.ShotBombFly, "ax", @progbits
.globl ShotBombFly
ShotBombFly:
    addiu $sp, $sp, -0x80
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x24($sp)
    move $s1, $a0
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    bne $t6, $zero, 10f
     sw $s0, 0x20($sp)
    addiu $s2, $a0, 0x18
    lh $a2, 0x3C($s1)
    lh $a3, 0x10($s1)
    addiu $t7, $sp, 0x5E
    sw $t7, 0x10($sp)
    move $a0, $s2
    jal ShotSeek
     lui $a1, 0xA0                        # 0x00A00000
    sh $v0, 0x3A($s1)
    lh $a0, 0x3A($s1)
    li $at, -0x1
    beq $a0, $at, 4f
     sll $t9, $a0, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 5
    addu $t9, $t9, $a0
    sll $t9, $t9, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 2
    lui $at, %hi(riders+0x51A)
    addu $at, $at, $t9
    li $t8, 0x1
    sb $t8, %lo(riders+0x51A)($at)
    lh $t2, 0x3C($s1)
    lh $t1, 0x5E($sp)
    nop
    subu $t3, $t1, $t2
    andi $t4, $t3, 0xFFF
    sll $t5, $t4, 16
    sra $t6, $t5, 16
    slti $at, $t6, 0x801
    bne $at, $zero, 1f
     sh $t4, 0x5E($sp)
    addiu $t2, $t4, -0x1000
    sh $t2, 0x5E($sp)
1:
    lh $v0, 0x5E($sp)
    nop
    slti $at, $v0, 0x11
    bne $at, $zero, 2f
     slti $at, $v0, -0x10
    li $v0, 0x10
    slti $at, $v0, -0x10
2:
    beq $at, $zero, 3f
     sh $v0, 0x5E($sp)
    li $v0, -0x10
    sh $v0, 0x5E($sp)
3:
    lh $t3, 0x3C($s1)
    lh $t5, 0x5E($sp)
    nop
    addu $t6, $t3, $t5
    sh $t6, 0x3C($s1)
4:
    lh $a0, 0x3C($s1)
    jal Sine
     nop
    lh $a0, 0x3C($s1)
    jal Cosine
     move $s0, $v0
    sw $v0, 0x74($sp)
    lw $a3, 0x28($s1)
    move $a1, $s0
    sra $a0, $s0, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a1, 0x74($sp)
    lw $a3, 0x28($s1)
    move $s0, $v1
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t0, 0x1C($s1)
    nop
    sw $t0, 0x64($sp)
    lw $t9, 0x18($s1)
    lw $t2, 0x2C($s1)
    lw $t5, 0x20($s1)
    lh $a0, 0x3E($s1)
    addu $a1, $t9, $s0
    addu $t3, $t0, $t2
    addu $a2, $t5, $v1
    sw $a1, 0x18($s1)
    sw $t3, 0x1C($s1)
    jal GroundCellFind
     sw $a2, 0x20($s1)
    sh $v0, 0x3E($s1)
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    jal GroundHeight
     nop
    lw $t0, 0x1C($s1)
    lui $at, 0xA                         # 0x000A0000
    addu $a0, $v0, $at
    slt $at, $t0, $a0
    beq $at, $zero, 5f
     lui $a3, 0x2                         # 0x00020000
    sw $a0, 0x1C($s1)
    move $t0, $a0
5:
    lw $t7, 0x64($sp)
    lui $at, 0xFFFE                      # 0xFFFE0000
    subu $t8, $t0, $t7
    addu $t9, $t8, $at
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    sw $t9, 0x2C($s1)
    addiu $t1, $sp, 0x6C
    addiu $t2, $sp, 0x68
    sw $t2, 0x14($sp)
    jal GroundWallsPush
     sw $t1, 0x10($sp)
    lw $t3, 0x6C($sp)
    lw $t5, 0x68($sp)
    bne $t3, $zero, 6f
     move $s0, $zero
    beq $t5, $zero, 7f
     nop
6:
    sh $zero, 0x38($s1)
    lw $t4, 0x6C($sp)
    lw $t6, 0x18($s1)
    lw $t8, 0x20($s1)
    addu $t7, $t6, $t4
    sw $t7, 0x18($s1)
    lw $t9, 0x68($sp)
    nop
    addu $t1, $t8, $t9
    sw $t1, 0x20($s1)
7:
    lhu $t2, 0x10($s1)
    move $a0, $s2
    beq $s0, $t2, 8f
     lui $a1, 0x3                         # 0x00030000
    sll $a3, $s0, 16
    sra $t3, $a3, 16
    move $a3, $t3
    jal TouchBallRider
     li $a2, 0x80
    beq $v0, $zero, 8f
     sll $t6, $s0, 2
    subu $t6, $t6, $s0
    sll $t6, $t6, 5
    addu $t6, $t6, $s0
    sll $t6, $t6, 2
    subu $t6, $t6, $s0
    lhu $t5, 0x10($s1)
    sll $t6, $t6, 2
    lui $at, %hi(riders+0x2D2)
    addu $at, $at, $t6
    sh $t5, %lo(riders+0x2D2)($at)
    sh $zero, 0x38($s1)
    li $s0, 0x4
8:
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x4
    bne $at, $zero, 7b
     nop
    lh $v0, 0x38($s1)
    li $a3, 0x4
    bne $v0, $zero, 9f
     addiu $t4, $v0, -0x1
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    lhu $a3, 0x10($s1)
    jal BombBlastMake
     nop
    jal ObjectFree
     move $a0, $s1
    b 11f
     lw $ra, 0x2C($sp)
9:
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal ShotTrailMake
     sh $t4, 0x38($s1)
10:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(ShotBombDraw)
    addiu $a1, $a1, %lo(ShotBombDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s1
    lw $ra, 0x2C($sp)
11:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 8004BFA0 ShotBombInit
# WHAT IT DOES: Starts the bomb.
# HOW: As ShotPlainInit.
# Entry: the shot; arg is the rider who fires. Exit: nothing.
.section .text.ShotBombInit, "ax", @progbits
.globl ShotBombInit
ShotBombInit:
    addiu $sp, $sp, -0x68
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0x12C
    li $t7, -0x1
    lui $t8, 0x11                        # 0x00110000
    sh $t6, 0x38($a0)
    sh $t7, 0x3A($a0)
    sw $t8, 0x28($a0)
    li $t9, 0x1000
    sw $zero, 0x60($sp)
    sw $zero, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t1, 0x10($a0)
    lui $t3, %hi(riders)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addiu $t3, $t3, %lo(riders)
    addu $v0, $t2, $t3
    lw $t4, 0x2FC($v0)
    move $s0, $a0
    andi $t5, $t4, 0x400
    beq $t5, $zero, 1f
     addiu $a1, $sp, 0x58
    li $t6, -0x1000
    sw $t6, 0x58($sp)
    lhu $t7, 0x10($a0)
    nop
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $v0, $t8, $t3
1:
    addiu $a0, $v0, 0x94
    jal TurnPoint
     addiu $a2, $sp, 0x4C
    lw $a3, 0x4C($sp)
    nop
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x54($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    beq $v0, $zero, 2f
     nop
    lw $a1, 0x28($s0)
    lw $a3, 0x50($sp)
    sw $v0, 0x48($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x48($sp)
    move $a0, $v0
    move $a1, $v1
    jal __ll_div
     sra $a2, $a3, 31
    lw $a0, 0x28($s0)
    sw $v1, 0x2C($s0)
    b 3f
     subu $a0, $zero, $a0
2:
    lw $a0, 0x28($s0)
    nop
    subu $a0, $zero, $a0
    sw $a0, 0x2C($s0)
3:
    lhu $t3, 0x10($s0)
    li $a3, 0x60C
    multu $t3, $a3
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    lw $t4, 0x2C($s0)
    lui $t8, 0x28                        # 0x00280000
    lui $t9, 0x10                        # 0x00100000
    addiu $a1, $sp, 0x58
    addiu $a2, $s0, 0x18
    mflo $t1
    addu $v0, $v1, $t1
    lw $t5, 0x44($v0)
    sw $a0, 0x28($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x2C($s0)
    lh $t7, 0x2EC($v0)
    lui $t5, 0xFFF0                      # 0xFFF00000
    sh $t7, 0x3C($s0)
    sw $zero, 0x60($sp)
    sw $t8, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t2, 0x10($s0)
    nop
    multu $t2, $a3
    mflo $t3
    addu $v0, $v1, $t3
    lw $t1, 0x2FC($v0)
    nop
    andi $t4, $t1, 0x400
    beq $t4, $zero, 4f
     nop
    sw $t5, 0x58($sp)
    lhu $t8, 0x10($s0)
    lh $t6, 0x3C($s0)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t7, $t6, 0x800
    sh $t7, 0x3C($s0)
    addu $v0, $v1, $t9
4:
    jal TurnPoint
     addiu $a0, $v0, 0x94
    lhu $t2, 0x10($s0)
    lui $t1, %hi(riders)
    sll $t3, $t2, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 5
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 2
    addiu $t1, $t1, %lo(riders)
    addu $v0, $t3, $t1
    lw $t5, 0xA8($v0)
    lw $t4, 0x18($s0)
    lw $t7, 0x1C($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x18($s0)
    lw $t8, 0xAC($v0)
    lw $t2, 0x20($s0)
    addu $t9, $t7, $t8
    sw $t9, 0x1C($s0)
    lw $t3, 0xB0($v0)
    lui $a0, %hi(loaded_blocks+0x3C)
    addu $t1, $t2, $t3
    sw $t1, 0x20($s0)
    lh $t4, 0x502($v0)
    nop
    sh $t4, 0x3E($s0)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x4
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    jal ShotBombFly
     move $a0, $s0
    lui $a1, %hi(ShotBombFly)
    addiu $a1, $a1, %lo(ShotBombFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8004C274 ShotParachuteDraw
# WHAT IT DOES: Draws the parachute shot.
# HOW: As ShotPlainDraw.
# Entry: the shot. Exit: nothing.
.section .text.ShotParachuteDraw, "ax", @progbits
.globl ShotParachuteDraw
ShotParachuteDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x40($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x88($sp)
    lw $a1, 0x88($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lb $t8, 0x40($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x40($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x64
    sw $at, 0x0($a0)
    lw $t7, 0x4($t9)
    nop
    sw $t7, 0x4($a0)
    lw $at, 0x8($t9)
    nop
    sw $at, 0x8($a0)
    lw $t7, 0xC($t9)
    nop
    sw $t7, 0xC($a0)
    lw $at, 0x10($t9)
    nop
    sw $at, 0x10($a0)
    lw $t7, 0x14($t9)
    nop
    sw $t7, 0x14($a0)
    lw $at, 0x18($t9)
    nop
    sw $at, 0x18($a0)
    lw $t7, 0x1C($t9)
    nop
    sw $t7, 0x1C($a0)
    lw $t8, 0x18($a1)
    nop
    sw $t8, 0x78($sp)
    lw $t6, 0x1C($a1)
    nop
    sw $t6, 0x7C($sp)
    lw $t9, 0x20($a1)
    sw $a1, 0x88($sp)
    jal MatrixMake
     sw $t9, 0x80($sp)
    lw $a1, 0x88($sp)
    nop
    sw $v0, 0x24($a1)
2:
    lw $t7, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(flat_drawing_begin)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x30($a1)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703F800
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xF800
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400200
    ori $t6, $t6, 0x200
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x3                         # 0x0003C03C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC03C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x34($a1)
    lui $t9, 0xE800                      # 0xE8000000
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xF500                      # 0xF5000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t7, 0x24($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t9, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, %hi(shot_square)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x400                       # 0x0400103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x103F
    addiu $t6, $t6, %lo(shot_square)
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x88
    jr $ra
     nop

# @routine 8004C5B4 ShotParachuteFly
# WHAT IT DOES: Moves the parachute shot and hits the rider in its way,
#   who is sent up on a parachute.
# HOW: As ShotPlainFly, turning by up to 18.
# Entry: the shot. Exit: hit_by of the rider hit is the owner; attack_coming of the one it seeks
#   is 1, so that he can guard himself.
.section .text.ShotParachuteFly, "ax", @progbits
.globl ShotParachuteFly
ShotParachuteFly:
    addiu $sp, $sp, -0x80
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s1, 0x24($sp)
    move $s1, $a0
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    bne $t6, $zero, 10f
     sw $s0, 0x20($sp)
    addiu $s2, $a0, 0x18
    lh $a2, 0x3C($s1)
    lh $a3, 0x10($s1)
    addiu $t7, $sp, 0x5E
    sw $t7, 0x10($sp)
    move $a0, $s2
    jal ShotSeek
     lui $a1, 0x120                       # 0x01200000
    sh $v0, 0x3A($s1)
    lh $a0, 0x3A($s1)
    li $at, -0x1
    beq $a0, $at, 4f
     sll $t9, $a0, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 5
    addu $t9, $t9, $a0
    sll $t9, $t9, 2
    subu $t9, $t9, $a0
    sll $t9, $t9, 2
    lui $at, %hi(riders+0x51A)
    addu $at, $at, $t9
    li $t8, 0x1
    sb $t8, %lo(riders+0x51A)($at)
    lh $t2, 0x3C($s1)
    lh $t1, 0x5E($sp)
    nop
    subu $t3, $t1, $t2
    andi $t4, $t3, 0xFFF
    sll $t5, $t4, 16
    sra $t6, $t5, 16
    slti $at, $t6, 0x801
    bne $at, $zero, 1f
     sh $t4, 0x5E($sp)
    addiu $t2, $t4, -0x1000
    sh $t2, 0x5E($sp)
1:
    lh $v0, 0x5E($sp)
    nop
    slti $at, $v0, 0x13
    bne $at, $zero, 2f
     slti $at, $v0, -0x12
    li $v0, 0x12
    slti $at, $v0, -0x12
2:
    beq $at, $zero, 3f
     sh $v0, 0x5E($sp)
    li $v0, -0x12
    sh $v0, 0x5E($sp)
3:
    lh $t3, 0x3C($s1)
    lh $t5, 0x5E($sp)
    nop
    addu $t6, $t3, $t5
    sh $t6, 0x3C($s1)
4:
    lh $a0, 0x3C($s1)
    jal Sine
     nop
    lh $a0, 0x3C($s1)
    jal Cosine
     move $s0, $v0
    sw $v0, 0x74($sp)
    lw $a3, 0x28($s1)
    move $a1, $s0
    sra $a0, $s0, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a1, 0x74($sp)
    lw $a3, 0x28($s1)
    move $s0, $v1
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t0, 0x1C($s1)
    nop
    sw $t0, 0x64($sp)
    lw $t9, 0x18($s1)
    lw $t2, 0x2C($s1)
    lw $t5, 0x20($s1)
    lh $a0, 0x3E($s1)
    addu $a1, $t9, $s0
    addu $t3, $t0, $t2
    addu $a2, $t5, $v1
    sw $a1, 0x18($s1)
    sw $t3, 0x1C($s1)
    jal GroundCellFind
     sw $a2, 0x20($s1)
    sh $v0, 0x3E($s1)
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    jal GroundHeight
     nop
    lw $t0, 0x1C($s1)
    lui $at, 0xA                         # 0x000A0000
    addu $a0, $v0, $at
    slt $at, $t0, $a0
    beq $at, $zero, 5f
     lui $a3, 0x2                         # 0x00020000
    sw $a0, 0x1C($s1)
    move $t0, $a0
5:
    lw $t7, 0x64($sp)
    lui $at, 0xFFFE                      # 0xFFFE0000
    subu $t8, $t0, $t7
    addu $t9, $t8, $at
    lh $a0, 0x3E($s1)
    lw $a1, 0x18($s1)
    lw $a2, 0x20($s1)
    sw $t9, 0x2C($s1)
    addiu $t1, $sp, 0x6C
    addiu $t2, $sp, 0x68
    sw $t2, 0x14($sp)
    jal GroundWallsPush
     sw $t1, 0x10($sp)
    lw $t3, 0x6C($sp)
    lw $t5, 0x68($sp)
    bne $t3, $zero, 6f
     move $s0, $zero
    beq $t5, $zero, 7f
     nop
6:
    sh $zero, 0x38($s1)
    lw $t4, 0x6C($sp)
    lw $t6, 0x18($s1)
    lw $t8, 0x20($s1)
    addu $t7, $t6, $t4
    sw $t7, 0x18($s1)
    lw $t9, 0x68($sp)
    nop
    addu $t1, $t8, $t9
    sw $t1, 0x20($s1)
7:
    lhu $t2, 0x10($s1)
    move $a0, $s2
    beq $s0, $t2, 8f
     lui $a1, 0x3                         # 0x00030000
    sll $a3, $s0, 16
    sra $t3, $a3, 16
    move $a3, $t3
    jal TouchBallRider
     li $a2, 0x100
    beq $v0, $zero, 8f
     sll $t6, $s0, 2
    subu $t6, $t6, $s0
    sll $t6, $t6, 5
    addu $t6, $t6, $s0
    sll $t6, $t6, 2
    subu $t6, $t6, $s0
    lhu $t5, 0x10($s1)
    sll $t6, $t6, 2
    lui $at, %hi(riders+0x2D2)
    addu $at, $at, $t6
    sh $t5, %lo(riders+0x2D2)($at)
    sh $zero, 0x38($s1)
    li $s0, 0x4
8:
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x4
    bne $at, $zero, 7b
     nop
    lh $v0, 0x38($s1)
    li $a3, 0x1
    bne $v0, $zero, 9f
     addiu $t4, $v0, -0x1
    li $a0, 0xA
    move $a1, $s2
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal HitBurstMakeAtPlace
     li $a3, 0x2
    jal ObjectFree
     move $a0, $s1
    b 11f
     lw $ra, 0x2C($sp)
9:
    lw $a0, 0x18($s1)
    lw $a1, 0x1C($s1)
    lw $a2, 0x20($s1)
    jal ShotTrailMake
     sh $t4, 0x38($s1)
10:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(ShotParachuteDraw)
    addiu $a1, $a1, %lo(ShotParachuteDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s1
    lw $ra, 0x2C($sp)
11:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x80

# @routine 8004C8F0 ShotParachuteInit
# WHAT IT DOES: Starts the parachute shot.
# HOW: As ShotPlainInit.
# Entry: the shot; arg is the rider who fires. Exit: nothing.
.section .text.ShotParachuteInit, "ax", @progbits
.globl ShotParachuteInit
ShotParachuteInit:
    addiu $sp, $sp, -0x68
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0x12C
    li $t7, -0x1
    lui $t8, 0x13                        # 0x00130000
    sh $t6, 0x38($a0)
    sh $t7, 0x3A($a0)
    sw $t8, 0x28($a0)
    li $t9, 0x1000
    sw $zero, 0x60($sp)
    sw $zero, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t1, 0x10($a0)
    lui $t3, %hi(riders)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addiu $t3, $t3, %lo(riders)
    addu $v0, $t2, $t3
    lw $t4, 0x2FC($v0)
    move $s0, $a0
    andi $t5, $t4, 0x400
    beq $t5, $zero, 1f
     addiu $a1, $sp, 0x58
    li $t6, -0x1000
    sw $t6, 0x58($sp)
    lhu $t7, 0x10($a0)
    nop
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addu $v0, $t8, $t3
1:
    addiu $a0, $v0, 0x94
    jal TurnPoint
     addiu $a2, $sp, 0x4C
    lw $a3, 0x4C($sp)
    nop
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $a3, 0x54($sp)
    sw $v0, 0x38($sp)
    sra $a2, $a3, 31
    sw $a2, 0x20($sp)
    move $a0, $a2
    sw $v1, 0x3C($sp)
    sw $a3, 0x24($sp)
    jal __ll_mul
     move $a1, $a3
    lw $t7, 0x3C($sp)
    lw $t6, 0x38($sp)
    addu $a1, $v1, $t7
    sltu $at, $a1, $t7
    addu $a0, $at, $v0
    jal SquareRoot
     addu $a0, $a0, $t6
    beq $v0, $zero, 2f
     nop
    lw $a1, 0x28($s0)
    lw $a3, 0x50($sp)
    sw $v0, 0x48($sp)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x48($sp)
    move $a0, $v0
    move $a1, $v1
    jal __ll_div
     sra $a2, $a3, 31
    lw $a0, 0x28($s0)
    sw $v1, 0x2C($s0)
    b 3f
     subu $a0, $zero, $a0
2:
    lw $a0, 0x28($s0)
    nop
    subu $a0, $zero, $a0
    sw $a0, 0x2C($s0)
3:
    lhu $t3, 0x10($s0)
    li $a3, 0x60C
    multu $t3, $a3
    lui $v1, %hi(riders)
    addiu $v1, $v1, %lo(riders)
    lw $t4, 0x2C($s0)
    lui $t8, 0x28                        # 0x00280000
    lui $t9, 0x10                        # 0x00100000
    addiu $a1, $sp, 0x58
    addiu $a2, $s0, 0x18
    mflo $t1
    addu $v0, $v1, $t1
    lw $t5, 0x44($v0)
    sw $a0, 0x28($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x2C($s0)
    lh $t7, 0x2EC($v0)
    lui $t5, 0xFFF0                      # 0xFFF00000
    sh $t7, 0x3C($s0)
    sw $zero, 0x60($sp)
    sw $t8, 0x5C($sp)
    sw $t9, 0x58($sp)
    lhu $t2, 0x10($s0)
    nop
    multu $t2, $a3
    mflo $t3
    addu $v0, $v1, $t3
    lw $t1, 0x2FC($v0)
    nop
    andi $t4, $t1, 0x400
    beq $t4, $zero, 4f
     nop
    sw $t5, 0x58($sp)
    lhu $t8, 0x10($s0)
    lh $t6, 0x3C($s0)
    sll $t9, $t8, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 5
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    subu $t9, $t9, $t8
    sll $t9, $t9, 2
    addiu $t7, $t6, 0x800
    sh $t7, 0x3C($s0)
    addu $v0, $v1, $t9
4:
    jal TurnPoint
     addiu $a0, $v0, 0x94
    lhu $t2, 0x10($s0)
    lui $t1, %hi(riders)
    sll $t3, $t2, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 5
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 2
    addiu $t1, $t1, %lo(riders)
    addu $v0, $t3, $t1
    lw $t5, 0xA8($v0)
    lw $t4, 0x18($s0)
    lw $t7, 0x1C($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x18($s0)
    lw $t8, 0xAC($v0)
    lw $t2, 0x20($s0)
    addu $t9, $t7, $t8
    sw $t9, 0x1C($s0)
    lw $t3, 0xB0($v0)
    lui $a0, %hi(loaded_blocks+0x3C)
    addu $t1, $t2, $t3
    sw $t1, 0x20($s0)
    lh $t4, 0x502($v0)
    nop
    sh $t4, 0x3E($s0)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x1
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    jal ShotParachuteFly
     move $a0, $s0
    lui $a1, %hi(ShotParachuteFly)
    addiu $a1, $a1, %lo(ShotParachuteFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68
