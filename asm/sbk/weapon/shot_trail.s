# The puffs a shot leaves behind it: they grow and fade.

.set noreorder
.set noat
.set nomacro

# @routine 8004E604 ShotTrailDraw
# WHAT IT DOES: Draws a puff into the current view.
# HOW: The matrix, with its size, is made on the frame's first view and kept
#   for the others.
# Entry: the puff. Exit: nothing.
.section .text.ShotTrailDraw, "ax", @progbits
.globl ShotTrailDraw
ShotTrailDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x35($a0)
1:
    lbu $t8, 0x35($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x35($a1)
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
    lh $t8, 0x32($a1)
    nop
    sll $t6, $t8, 8
    sh $t6, 0x64($sp)
    lh $t9, 0x32($a1)
    nop
    sll $t7, $t9, 8
    sh $t7, 0x6C($sp)
    lh $t8, 0x32($a1)
    nop
    sll $t6, $t8, 8
    sh $t6, 0x74($sp)
    lw $t9, 0x18($a1)
    nop
    sw $t9, 0x78($sp)
    lw $t7, 0x1C($a1)
    nop
    sw $t7, 0x7C($sp)
    lw $t8, 0x20($a1)
    sw $a1, 0x88($sp)
    jal MatrixMake
     sw $t8, 0x80($sp)
    lw $a1, 0x88($sp)
    nop
    sw $v0, 0x24($a1)
2:
    lw $t6, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t6, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t8, %hi(puff_setup_dl)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    addiu $t8, $t8, %lo(puff_setup_dl)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFA00                      # 0xFA000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lh $t7, 0x30($a1)
    li $at, -0x100
    andi $t8, $t7, 0xFF
    or $t6, $t8, $at
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD50                      # 0xFD500000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x2C($a1)
    lui $t7, 0x708                       # 0x07080200
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x200
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t9, 0xF550                      # 0xF5500000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $ra, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x703                       # 0x0703F800
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0xF800
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x8                         # 0x00080200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xF540                      # 0xF5400200
    ori $t7, $t7, 0x200
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x3                         # 0x0003C03C
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0xC03C
    lui $t9, 0xF200                      # 0xF2000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0x28($a1)
    lui $t8, 0xE800                      # 0xE8000000
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xF500                      # 0xF5000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x700                       # 0x07000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x100
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0xC000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x102                       # 0x01020040
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x40
    sw $t7, 0x0($v0)
    lw $t8, 0x24($a1)
    lui $t9, 0x100                       # 0x01000040
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x40
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, %hi(billboard_mtx)
    sw $t9, 0x0($v0)
    lw $t7, %lo(billboard_mtx)($t7)
    lui $t9, %hi(shot_square)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x400                       # 0x0400103F
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x103F
    addiu $t9, $t9, %lo(shot_square)
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x6                         # 0x00060200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xB106                      # 0xB1060402
    ori $t8, $t8, 0x402
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x88
    jr $ra
     nop

# @routine 8004E960 ShotTrailUpdate
# WHAT IT DOES: Runs a puff until it has faded.
# HOW: Each frame 0x30 less alpha and 3/16 more size.
# Entry: the puff. Exit: nothing.
.section .text.ShotTrailUpdate, "ax", @progbits
.globl ShotTrailUpdate
ShotTrailUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lh $t7, 0x30($a0)
    lh $t9, 0x32($a0)
    addiu $t8, $t7, -0x30
    sh $t8, 0x30($a0)
    lh $t1, 0x30($a0)
    addiu $t0, $t9, 0x3
    slti $at, $t1, 0x21
    beq $at, $zero, 1f
     sh $t0, 0x32($a0)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(ShotTrailDraw)
    addiu $a1, $a1, %lo(ShotTrailDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_7)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004E9D0 ShotTrailInit
# WHAT IT DOES: Starts a puff.
# HOW: Looks its image up. It is first drawn on the next frame.
# Entry: the puff. Exit: nothing.
.section .text.ShotTrailInit, "ax", @progbits
.globl ShotTrailInit
ShotTrailInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    li $t6, 0xF0
    li $t7, 0x10
    move $s0, $a0
    sh $t6, 0x30($a0)
    sh $t7, 0x32($a0)
    lui $a0, %hi(loaded_blocks+0x3C)
    lh $a0, %lo(loaded_blocks+0x3C)($a0)
    jal MemoryAddress
     nop
    lbu $a1, 0x34($s0)
    move $a0, $v0
    addiu $a2, $s0, 0x2C
    jal SpriteFind
     addiu $a3, $s0, 0x28
    lui $a1, %hi(ShotTrailUpdate)
    addiu $a1, $a1, %lo(ShotTrailUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8004EA34 ShotTrailMake
# WHAT IT DOES: Makes a puff at a place.
# HOW: The object keeps what its last owner left, so every field is set here
#   or by the first frame, but not the matrix, which the drawing makes.
# Entry: the place, the image's number in the file. Exit: nothing.
.section .text.ShotTrailMake, "ax", @progbits
.globl ShotTrailMake
ShotTrailMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(ShotTrailInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(ShotTrailInit)
    li $a2, 0x2
    jal ObjectMakeRaw
     move $a1, $zero
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lh $t6, 0x26($sp)
    nop
    sb $t6, 0x34($v0)
    lw $t7, 0x18($sp)
    nop
    sw $t7, 0x18($v0)
    lw $t8, 0x1C($sp)
    nop
    sw $t8, 0x1C($v0)
    lw $t9, 0x20($sp)
    nop
    sw $t9, 0x20($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
