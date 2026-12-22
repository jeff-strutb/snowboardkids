# The shots of the shot game: they fly straight on, and the targets look for
# them on a list the rider keeps.

.set noreorder
.set noat
.set nomacro

# @routine 8004D280 TargetShotDraw
# WHAT IT DOES: Draws a shot of the shot game.
# HOW: A flat square turned to the eye. The matrix is made once a frame, by the
#   first view that is near enough.
# Entry: the shot. Exit: nothing.
.section .text.TargetShotDraw, "ax", @progbits
.globl TargetShotDraw
TargetShotDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x90
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x58($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x90($sp)
    lw $a1, 0x90($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lb $t8, 0x58($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x58($a1)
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

# @routine 8004D5C0 TargetShotFly
# WHAT IT DOES: Moves a shot of the shot game and puts it where the targets look.
# HOW: Straight on, 10 units over the ground at the lowest. It ends at a wall, at a
#   target or when its time is up, and only then does the rider get it back to
#   fire again. Each frame it goes to the front of the rider's list, which
#   starts empty.
# Entry: the shot. Exit: shots is its node; shots_left goes up when it ends.
.section .text.TargetShotFly, "ax", @progbits
.globl TargetShotFly
TargetShotFly:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x70
    sw $s0, 0x20($sp)
    move $s0, $a0
    bne $t6, $zero, 7f
     sw $ra, 0x24($sp)
    lb $t7, 0x54($a0)
    addiu $a1, $s0, 0x18
    bne $t7, $zero, 3f
     li $a2, 0x7F
    lh $a0, 0x3C($a0)
    jal Sine
     nop
    sw $v0, 0x68($sp)
    lh $a0, 0x3C($s0)
    jal Cosine
     nop
    sw $v0, 0x64($sp)
    lw $a3, 0x28($s0)
    lw $a1, 0x68($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    sw $v1, 0x3C($sp)
    lw $a3, 0x28($s0)
    lw $a1, 0x64($sp)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t0, 0x1C($s0)
    lw $t5, 0x3C($sp)
    sw $t0, 0x54($sp)
    lw $t4, 0x18($s0)
    lw $t7, 0x2C($s0)
    lw $t9, 0x20($s0)
    lh $a0, 0x3E($s0)
    addu $a1, $t4, $t5
    addu $t8, $t0, $t7
    addu $a2, $t9, $v1
    sw $a1, 0x18($s0)
    sw $t8, 0x1C($s0)
    jal GroundCellFind
     sw $a2, 0x20($s0)
    sh $v0, 0x3E($s0)
    lh $a0, 0x3E($s0)
    lw $a1, 0x18($s0)
    lw $a2, 0x20($s0)
    jal GroundHeight
     nop
    lw $t0, 0x1C($s0)
    lui $at, 0xA                         # 0x000A0000
    addu $a0, $v0, $at
    slt $at, $t0, $a0
    beq $at, $zero, 1f
     lui $a3, 0x2                         # 0x00020000
    sw $a0, 0x1C($s0)
    move $t0, $a0
1:
    lw $t3, 0x54($sp)
    lui $at, 0xFFFE                      # 0xFFFE0000
    subu $t4, $t0, $t3
    addu $t5, $t4, $at
    lh $a0, 0x3E($s0)
    lw $a1, 0x18($s0)
    lw $a2, 0x20($s0)
    sw $t5, 0x2C($s0)
    addiu $t6, $sp, 0x5C
    addiu $t7, $sp, 0x58
    sw $t7, 0x14($sp)
    jal GroundWallsPush
     sw $t6, 0x10($sp)
    lw $t8, 0x5C($sp)
    lw $t9, 0x58($sp)
    bne $t8, $zero, 2f
     li $a0, 0xA
    beq $t9, $zero, 4f
     nop
2:
    sh $zero, 0x38($s0)
    lw $t2, 0x5C($sp)
    lw $t1, 0x18($s0)
    lw $t4, 0x20($s0)
    addu $t3, $t1, $t2
    sw $t3, 0x18($s0)
    lw $t5, 0x58($sp)
    addiu $a1, $s0, 0x18
    addu $t6, $t4, $t5
    sw $t6, 0x20($s0)
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    b 5f
     lh $v0, 0x38($s0)
3:
    sh $zero, 0x38($s0)
    li $a0, 0x11
    jal SoundRequestOnce
     li $a3, 0x32
4:
    lh $v0, 0x38($s0)
5:
    nop
    bne $v0, $zero, 6f
     addiu $t3, $v0, -0x1
    lw $a0, 0x18($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x20($s0)
    jal HitBurstMakeAtPlace
     li $a3, 0x2
    jal ObjectFree
     move $a0, $s0
    lhu $t7, 0x10($s0)
    lui $t9, %hi(riders)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    addiu $t9, $t9, %lo(riders)
    addu $v0, $t8, $t9
    lh $t1, 0x510($v0)
    nop
    addiu $t2, $t1, 0x1
    b 8f
     sh $t2, 0x510($v0)
    addiu $t3, $v0, -0x1
6:
    sh $t3, 0x38($s0)
    lw $a0, 0x18($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x20($s0)
    addiu $t4, $s0, 0x18
    sw $t4, 0x2C($sp)
    jal ShotTrailMake
     li $a3, 0x5
    lw $t5, 0x2C($sp)
    lhu $t1, 0x10($s0)
    lw $at, 0x0($t5)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sw $at, 0x44($s0)
    lw $t8, 0x4($t5)
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    sw $t8, 0x48($s0)
    lw $at, 0x8($t5)
    lui $t3, %hi(riders)
    subu $t2, $t2, $t1
    lui $t9, 0x3                         # 0x00030000
    sll $t2, $t2, 2
    addiu $t3, $t3, %lo(riders)
    sw $t9, 0x50($s0)
    addu $v0, $t2, $t3
    sw $at, 0x4C($s0)
    lw $t4, 0x50C($v0)
    addiu $t7, $s0, 0x40
    sw $t4, 0x40($s0)
    sw $t7, 0x50C($v0)
7:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(TargetShotDraw)
    addiu $a1, $a1, %lo(TargetShotDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s0
8:
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8004D880 TargetShotInit
# WHAT IT DOES: Starts a shot of the shot game.
# HOW: The rider's body gives the way it rises and the place it starts from, 40
#   units up and 16 ahead, or behind when he rides tail first; his own rise is
#   added. Then it takes its first step.
# Entry: the shot; arg is the rider who fires. Exit: nothing.
.section .text.TargetShotInit, "ax", @progbits
.globl TargetShotInit
TargetShotInit:
    addiu $sp, $sp, -0x68
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0x12C
    li $t7, -0x1
    lui $t8, 0x12                        # 0x00120000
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
    li $a1, 0x5
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    sb $zero, 0x54($s0)
    jal TargetShotFly
     move $a0, $s0
    lui $a1, %hi(TargetShotFly)
    addiu $a1, $a1, %lo(TargetShotFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68
