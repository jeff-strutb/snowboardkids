# The three stars that go round a dazed rider's head.

.set noreorder
.set noat
.set nomacro

# @routine 800625D8 DizzyStarDraw
# WHAT IT DOES: Draws a star.
# HOW: A 16 by 16 picture of 16 colours on a square that is turned to the eye.
# Entry: the star. Exit: nothing.
.section .text.DizzyStarDraw, "ax", @progbits
.globl DizzyStarDraw
DizzyStarDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x34($a0)
1:
    lbu $t8, 0x34($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x34($a1)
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
    lui $t9, %hi(cutout_setup_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(cutout_setup_dl)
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
    lui $ra, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703F800
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xF800
    lui $t7, 0xF300                      # 0xF3000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x8                         # 0x00080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF540                      # 0xF5400200
    ori $t8, $t8, 0x200
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x3                         # 0x0003C03C
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC03C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t7, 0x2C($a1)
    lui $t6, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x700                       # 0x07000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0xC000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v0)
    lw $t6, 0x24($a1)
    lui $t7, 0x100                       # 0x01000040
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x40
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t8, %hi(billboard_mtx)
    sw $t7, 0x0($v0)
    lw $t8, %lo(billboard_mtx)($t8)
    lui $t7, %hi(dizzy_star_corners)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x0400103F
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x103F
    addiu $t7, $t7, %lo(dizzy_star_corners)
    sw $t7, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x6                         # 0x00060200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xB106                      # 0xB1060402
    ori $t6, $t6, 0x402
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x88
    jr $ra
     nop

# @routine 800628DC DizzyStarUpdate
# WHAT IT DOES: Takes a star round the head of its rider while he is dazed.
# HOW: Bit 0x10000 of flags says he is. The head goes by the eighth part of his
#   model; the star is 8 units above it and 8 from its middle.
# Entry: the star. Exit: nothing.
.section .text.DizzyStarUpdate, "ax", @progbits
.globl DizzyStarUpdate
DizzyStarUpdate:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lbu $t6, 0x35($a0)
    lui $t8, %hi(riders)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(riders)
    addu $v0, $t7, $t8
    lw $t9, 0x2FC($v0)
    move $s0, $a0
    sll $t0, $t9, 15
    bltz $t0, 1f
     lui $a1, %hi(dizzy_star_center)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x1C($sp)
1:
    addiu $a0, $v0, 0x174
    addiu $a1, $a1, %lo(dizzy_star_center)
    jal TurnPoint
     addiu $a2, $s0, 0x18
    lbu $t1, 0x35($s0)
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
    lw $t5, 0x188($v0)
    lw $t4, 0x18($s0)
    lw $t7, 0x1C($s0)
    addu $t6, $t4, $t5
    sw $t6, 0x18($s0)
    lw $t8, 0x18C($v0)
    lui $at, 0x8                         # 0x00080000
    addu $t9, $t7, $t8
    addu $t0, $t9, $at
    lh $t4, 0x28($s0)
    sw $t0, 0x1C($s0)
    lw $t2, 0x190($v0)
    lw $t1, 0x20($s0)
    addiu $t5, $t4, 0xC0
    sh $t5, 0x28($s0)
    lh $a0, 0x28($s0)
    addu $t3, $t1, $t2
    jal Sine
     sw $t3, 0x20($s0)
    lw $t6, 0x18($s0)
    sll $t7, $v0, 7
    lh $a0, 0x28($s0)
    subu $t8, $t6, $t7
    jal Cosine
     sw $t8, 0x18($s0)
    lw $t9, 0x20($s0)
    sll $t0, $v0, 7
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(DizzyStarDraw)
    addu $t1, $t9, $t0
    sw $t1, 0x20($s0)
    addiu $a1, $a1, %lo(DizzyStarDraw)
    addiu $a0, $a0, %lo(scene_draw_list_7)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
2:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80062A10 DizzyStarInit
# WHAT IT DOES: Gets a star its picture.
# HOW: From the effects' file.
# Entry: the star. Exit: nothing.
.section .text.DizzyStarInit, "ax", @progbits
.globl DizzyStarInit
DizzyStarInit:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    lui $a0, %hi(loaded_blocks+0x38)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x18($sp)
    move $a0, $v0
    li $a1, 0x35
    addiu $a2, $v1, 0x30
    jal SpriteFind
     addiu $a3, $v1, 0x2C
    lw $a0, 0x18($sp)
    lui $a1, %hi(DizzyStarUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(DizzyStarUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80062A64 DizzyStarsMake
# WHAT IT DOES: Puts three stars round a rider's head.
# HOW: A third of a turn apart.
# Entry: the rider's number. Exit: nothing.
.section .text.DizzyStarsMake, "ax", @progbits
.globl DizzyStarsMake
DizzyStarsMake:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    lui $a0, %hi(DizzyStarInit)
    sw $ra, 0x14($sp)
    addiu $a0, $a0, %lo(DizzyStarInit)
    sw $a0, 0x18($sp)
    move $a1, $zero
    jal ObjectMakeRaw
     li $a2, 0x4
    beq $v0, $zero, 1f
     move $a1, $zero
    lh $t6, 0x22($sp)
    sh $zero, 0x28($v0)
    sb $t6, 0x35($v0)
1:
    lw $a0, 0x18($sp)
    jal ObjectMakeRaw
     li $a2, 0x4
    beq $v0, $zero, 2f
     move $a1, $zero
    lh $t7, 0x22($sp)
    li $t8, 0x555
    sh $t8, 0x28($v0)
    sb $t7, 0x35($v0)
2:
    lw $a0, 0x18($sp)
    jal ObjectMakeRaw
     li $a2, 0x4
    beq $v0, $zero, 3f
     li $t0, 0xAAA
    lh $t9, 0x22($sp)
    sh $t0, 0x28($v0)
    sb $t9, 0x35($v0)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop
