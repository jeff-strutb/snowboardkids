# The smoke around a rider who is thrown into the air.

.set noreorder
.set noat
.set nomacro

# @routine 8004F68C RiderSmokeDraw
# WHAT IT DOES: Draws a puff of smoke into the current view.
# HOW: The matrix is made on the first view that sees it and kept for the
#   others. Two frames to an image, a 32 by 32 one.
# Entry: the puff. Exit: nothing.
.section .text.RiderSmokeDraw, "ax", @progbits
.globl RiderSmokeDraw
RiderSmokeDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x98
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x28($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 3f
     lw $ra, 0x1C($sp)
    lb $t8, 0x28($s0)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x28($s0)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x78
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
    lw $t8, 0x18($s0)
    nop
    sw $t8, 0x8C($sp)
    lw $t6, 0x1C($s0)
    nop
    sw $t6, 0x90($sp)
    lw $t9, 0x20($s0)
    jal MatrixMake
     sw $t9, 0x94($sp)
    sw $v0, 0x24($s0)
2:
    lw $t7, 0x24($s0)
    lui $a0, %hi(loaded_blocks+0x38)
    beq $t7, $zero, 3f
     lw $ra, 0x1C($sp)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lb $a1, 0x29($s0)
    move $a0, $v0
    sra $t8, $a1, 1
    addiu $a1, $t8, 0x2F
    andi $t6, $a1, 0xFFFF
    move $a1, $t6
    addiu $a2, $sp, 0x74
    jal SpriteFind
     addiu $a3, $sp, 0x70
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t8, %hi(cutout_setup_dl)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    addiu $t8, $t8, %lo(cutout_setup_dl)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD50                      # 0xFD500000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lw $t7, 0x74($sp)
    lui $t9, 0x708                       # 0x07080200
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF550                      # 0xF5500000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t5, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x70F                       # 0x070FF400
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xF400
    lui $t6, 0xF300                      # 0xF3000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $ra, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF540                      # 0xF5400400
    ori $t6, $t6, 0x400
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x7                         # 0x0007C07C
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC07C
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x70($sp)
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
    lui $t6, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xC000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x40
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x24($s0)
    lui $t7, 0x100                       # 0x01000040
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x40
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t8, %hi(billboard_mtx)
    sw $t7, 0x0($v0)
    lw $t8, %lo(billboard_mtx)($t8)
    lui $t7, %hi(smoke_square)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x0400103F
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x103F
    addiu $t7, $t7, %lo(smoke_square)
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
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x98

# @routine 8004F9CC RiderSmokeUpdate
# WHAT IT DOES: Runs a puff of smoke for twelve frames. It does not move.
# HOW: Counts its age.
# Entry: the puff. Exit: nothing.
.section .text.RiderSmokeUpdate, "ax", @progbits
.globl RiderSmokeUpdate
RiderSmokeUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lb $t7, 0x29($a0)
    li $at, 0xC
    addiu $t8, $t7, 0x1
    sb $t8, 0x29($a0)
    lb $t9, 0x29($a0)
    nop
    bne $t9, $at, 1f
     nop
    jal ObjectFree
     nop
    b 3f
     lw $ra, 0x14($sp)
1:
    lb $t0, 0x29($a2)
    lui $a0, %hi(scene_draw_list_4)
    bgez $t0, 2f
     addiu $a0, $a0, %lo(scene_draw_list_4)
    sb $zero, 0x29($a2)
2:
    lui $a1, %hi(RiderSmokeDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(RiderSmokeDraw)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004FA44 RiderSmokeInit
# WHAT IT DOES: Starts a puff of smoke near a rider's seventh body part.
# HOW: Up to 2 units away on each axis, by chance.
# Entry: the puff. Exit: nothing.
.section .text.RiderSmokeInit, "ax", @progbits
.globl RiderSmokeInit
RiderSmokeInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, -0x1
    move $s0, $a0
    jal RandomDraw
     sb $t6, 0x29($a0)
    lhu $t9, 0x10($s0)
    lui $t1, %hi(riders+0x168)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    addu $t0, $t0, $t9
    sll $t0, $t0, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    addu $t1, $t1, $t0
    lw $t1, %lo(riders+0x168)($t1)
    addiu $t7, $v0, -0x80
    sll $t8, $t7, 10
    addu $t2, $t8, $t1
    jal RandomDraw
     sw $t2, 0x18($s0)
    lhu $t5, 0x10($s0)
    lui $t7, %hi(riders+0x16C)
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $t7, $t7, $t6
    lw $t7, %lo(riders+0x16C)($t7)
    addiu $t3, $v0, -0x80
    sll $t4, $t3, 10
    addu $t9, $t4, $t7
    jal RandomDraw
     sw $t9, 0x1C($s0)
    lhu $t1, 0x10($s0)
    lui $t3, %hi(riders+0x170)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addu $t3, $t3, $t2
    lw $t3, %lo(riders+0x170)($t3)
    addiu $t0, $v0, -0x80
    sll $t8, $t0, 10
    addu $t5, $t8, $t3
    sw $t5, 0x20($s0)
    jal RiderSmokeUpdate
     move $a0, $s0
    lui $a1, %hi(RiderSmokeUpdate)
    addiu $a1, $a1, %lo(RiderSmokeUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
