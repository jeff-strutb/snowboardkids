# The Ghost item that circles a rider: it grows, twinkles through four pictures and
# fades out at the end of its life.

.set noreorder
.set noat
.set nomacro

# @routine 8005E6D0 CirclingGhostDraw
# WHAT IT DOES: Draws the Ghost.
# HOW: When it has moved makes its matrix, the identity scaled by its size at its
#   place. The picture is the present one of its four, drawn through its alpha.
# Entry: the object. Exit: nothing.
.section .text.CirclingGhostDraw, "ax", @progbits
.globl CirclingGhostDraw
CirclingGhostDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x98
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x58($a0)
1:
    lbu $t8, 0x58($a1)
    addiu $t9, $sp, 0x6C
    beq $t8, $zero, 5f
     lui $t6, %hi(xform_identity)
    sb $zero, 0x58($a1)
    addiu $t6, $t6, %lo(xform_identity)
    lw $at, 0x0($t6)
    lw $t8, 0x4($t6)
    sw $at, 0x0($t9)
    sw $t8, 0x4($t9)
    lw $t8, 0xC($t6)
    lw $at, 0x8($t6)
    sw $t8, 0xC($t9)
    sw $at, 0x8($t9)
    lw $at, 0x10($t6)
    lw $t8, 0x14($t6)
    sw $at, 0x10($t9)
    sw $t8, 0x14($t9)
    lw $t8, 0x1C($t6)
    lw $at, 0x18($t6)
    addiu $a2, $sp, 0x6C
    addiu $a3, $sp, 0x7E
    li $a0, 0x3
    sw $t8, 0x1C($t9)
    sw $at, 0x18($t9)
    move $v1, $zero
2:
    move $v0, $a2
3:
    lh $t7, 0x0($v0)
    lh $t9, 0x56($a1)
    addiu $v1, $v1, 0x1
    multu $t7, $t9
    addiu $v0, $v0, 0x2
    mflo $t6
    bgez $t6, 4f
     sra $t8, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t8, $at, 12
4:
    bne $v1, $a0, 3b
     sh $t8, -0x2($v0)
    addiu $a2, $a2, 0x6
    bne $a2, $a3, 2b
     move $v1, $zero
    lw $t7, 0x18($a1)
    addiu $a0, $sp, 0x6C
    sw $t7, 0x80($sp)
    lw $t9, 0x1C($a1)
    nop
    sw $t9, 0x84($sp)
    lw $t6, 0x20($a1)
    sw $a1, 0x98($sp)
    jal MatrixMake
     sw $t6, 0x88($sp)
    lw $a1, 0x98($sp)
    nop
    sw $v0, 0x24($a1)
5:
    lw $t8, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t8, $zero, 6f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t6, %hi(circling_ghost_setup_dl)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t6, $t6, %lo(circling_ghost_setup_dl)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFA00                      # 0xFA000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t7, 0x0($v0)
    lh $t9, 0x50($a1)
    li $at, -0x100
    andi $t6, $t9, 0xFF
    or $t8, $t6, $at
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t9, 0x0($v0)
    lbu $t6, 0x5A($a1)
    lui $ra, 0xE600                      # 0xE6000000
    sll $t8, $t6, 2
    addu $t7, $a1, $t8
    lw $t9, 0x3C($t7)
    lui $t7, 0x708                       # 0x07080200
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x200
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t8, 0xF550                      # 0xF5500000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x70F                       # 0x070FF400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0xF400
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t7, 0xF540                      # 0xF5400400
    ori $t7, $t7, 0x400
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x7                         # 0x0007C07C
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0xC07C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t6, 0x0($v0)
    lbu $t8, 0x5A($a1)
    nop
    sll $t7, $t8, 2
    addu $t9, $a1, $t7
    lw $t6, 0x2C($t9)
    lui $t7, 0xE800                      # 0xE8000000
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF500                      # 0xF5000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x700                       # 0x07000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t6, $t6, 0x100
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0xC000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v0)
    lw $t7, 0x24($a1)
    lui $t6, 0x100                       # 0x01000040
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x40
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t8, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t8, %lo(billboard_mtx)($t8)
    lui $t6, %hi(circling_ghost_corners)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x0400103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t9, $t9, 0x103F
    addiu $t6, $t6, %lo(circling_ghost_corners)
    sw $t6, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x6                         # 0x00060200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t7, 0x0($v0)
6:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x98
    jr $ra
     nop

# @routine 8005EA4C CirclingGhostUpdate
# WHAT IT DOES: Moves the Ghost round its rider and ends it when its life is over.
# HOW: Unless paused, it grows to full size, changes picture every other frame and
#   lets its alpha swing between 0x40 and 0xE0; with no life left it fades out,
#   tells the rider there is one Ghost less and goes. Its place is a point
#   turned by its angle, then by the slope the rider is on.
# Entry: the object. Exit: nothing.
.section .text.CirclingGhostUpdate, "ax", @progbits
.globl CirclingGhostUpdate
CirclingGhostUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x60
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 6f
     sw $ra, 0x1C($sp)
    lh $t7, 0x56($a0)
    li $t0, 0x1000
    addiu $t8, $t7, 0x100
    sh $t8, 0x56($a0)
    lh $t9, 0x56($a0)
    lui $t1, %hi(frame_counter)
    slti $at, $t9, 0x1001
    bne $at, $zero, 1f
     nop
    sh $t0, 0x56($a0)
1:
    lh $t1, %lo(frame_counter)($t1)
    nop
    andi $t2, $t1, 0x1
    beq $t2, $zero, 2f
     nop
    lbu $t3, 0x5A($s0)
    nop
    addiu $t4, $t3, 0x1
    andi $t5, $t4, 0x3
    sb $t5, 0x5A($s0)
2:
    lh $v1, 0x54($s0)
    lui $t5, %hi(riders+0x2EC)
    beq $v1, $zero, 4f
     nop
    lh $t7, 0x50($s0)
    lh $t8, 0x52($s0)
    addiu $t6, $v1, -0x1
    addu $t9, $t7, $t8
    sh $t9, 0x50($s0)
    lh $v0, 0x50($s0)
    sh $t6, 0x54($s0)
    slti $at, $v0, 0xE0
    bne $at, $zero, 3f
     li $t0, -0x10
    lh $v0, 0x50($s0)
    sh $t0, 0x52($s0)
3:
    slti $at, $v0, 0x41
    beq $at, $zero, 5f
     li $t1, 0x10
    b 5f
     sh $t1, 0x52($s0)
4:
    lh $t2, 0x50($s0)
    lui $t7, %hi(riders)
    addiu $t3, $t2, -0x10
    sh $t3, 0x50($s0)
    lh $t4, 0x50($s0)
    nop
    bgtz $t4, 5f
     nop
    lbu $t5, 0x59($s0)
    addiu $t7, $t7, %lo(riders)
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $v0, $t6, $t7
    lh $t8, 0x2D8($v0)
    move $a0, $s0
    addiu $t9, $t8, -0x1
    jal ObjectFree
     sh $t9, 0x2D8($v0)
    b 7f
     lw $ra, 0x1C($sp)
5:
    lbu $t3, 0x59($s0)
    lh $t0, 0x28($s0)
    sll $t4, $t3, 2
    subu $t4, $t4, $t3
    sll $t4, $t4, 5
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    subu $t4, $t4, $t3
    addiu $t1, $t0, 0x60
    sh $t1, 0x28($s0)
    sll $t4, $t4, 2
    addu $t5, $t5, $t4
    lh $t5, %lo(riders+0x2EC)($t5)
    lh $t2, 0x28($s0)
    addiu $a0, $sp, 0x40
    subu $v0, $t2, $t5
    sll $a1, $v0, 16
    sra $t6, $a1, 16
    jal TurnY
     move $a1, $t6
    lui $a1, %hi(circling_star_place)
    addiu $a1, $a1, %lo(circling_star_place)
    addiu $a0, $sp, 0x40
    jal TurnPoint
     addiu $a2, $sp, 0x34
    lbu $t7, 0x59($s0)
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
    lh $a1, 0x2EA($v0)
    lh $a2, 0x2EC($v0)
    jal TurnXY
     addiu $a0, $sp, 0x40
    addiu $a0, $sp, 0x40
    addiu $a1, $sp, 0x34
    jal TurnPoint
     addiu $a2, $s0, 0x18
    lbu $t0, 0x59($s0)
    lui $t3, %hi(riders)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 5
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t3, $t3, %lo(riders)
    addu $v0, $t1, $t3
    lw $t2, 0x28($v0)
    lw $t4, 0x18($s0)
    lw $t6, 0x1C($s0)
    addu $t5, $t4, $t2
    sw $t5, 0x18($s0)
    lw $t7, 0x2C($v0)
    lw $t9, 0x20($s0)
    addu $t8, $t6, $t7
    sw $t8, 0x1C($s0)
    lw $t0, 0x30($v0)
    nop
    addu $t1, $t9, $t0
    sw $t1, 0x20($s0)
6:
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(CirclingGhostDraw)
    addiu $a1, $a1, %lo(CirclingGhostDraw)
    addiu $a0, $a0, %lo(scene_draw_list_7)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
7:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60
