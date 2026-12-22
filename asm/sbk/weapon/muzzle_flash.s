# The flash beside a rider who fires a shot.

.set noreorder
.set noat
.set nomacro

# @routine 8004EAA8 MuzzleFlashDraw
# WHAT IT DOES: Draws the flash into the current view.
# HOW: The matrix is made on the first view that sees it and kept for the
#   others. Two frames to an image, a 16 by 16 one.
# Entry: the flash. Exit: nothing.
.section .text.MuzzleFlashDraw, "ax", @progbits
.globl MuzzleFlashDraw
MuzzleFlashDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xA0
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x35($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 3f
     lw $ra, 0x1C($sp)
    lb $t8, 0x35($s0)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x35($s0)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x80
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
    sw $t8, 0x94($sp)
    lw $t6, 0x1C($s0)
    nop
    sw $t6, 0x98($sp)
    lw $t9, 0x20($s0)
    jal MatrixMake
     sw $t9, 0x9C($sp)
    sw $v0, 0x30($s0)
2:
    lw $t7, 0x30($s0)
    lui $a0, %hi(loaded_blocks+0x38)
    beq $t7, $zero, 3f
     lw $ra, 0x1C($sp)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lb $a1, 0x36($s0)
    move $a0, $v0
    sra $t8, $a1, 1
    addiu $a1, $t8, 0x36
    andi $t6, $a1, 0xFFFF
    move $a1, $t6
    addiu $a2, $sp, 0x7C
    jal SpriteFind
     addiu $a3, $sp, 0x78
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_begin)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $ra, 0x600                       # 0x06000000
    addiu $t7, $t7, %lo(flat_drawing_begin)
    sw $t7, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0x7C($sp)
    lui $t6, 0x708                       # 0x07080200
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF550                      # 0xF5500000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703F800
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xF800
    lui $t6, 0xF300                      # 0xF3000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x8                         # 0x00080200
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t9, 0xF540                      # 0xF5400200
    ori $t9, $t9, 0x200
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x3                         # 0x0003C03C
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t9, $t9, 0xC03C
    lui $t6, 0xF200                      # 0xF2000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lw $t6, 0x78($sp)
    lui $t7, 0xE800                      # 0xE8000000
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xF500                      # 0xF5000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x700                       # 0x07000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x100
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0xC000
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
    lw $t8, 0x30($s0)
    lui $t9, 0x100                       # 0x01000040
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x40
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, %hi(billboard_mtx)
    sw $t9, 0x0($v0)
    lw $t7, %lo(billboard_mtx)($t7)
    lui $t9, %hi(muzzle_flash_square)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x400                       # 0x0400103F
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x103F
    addiu $t9, $t9, %lo(muzzle_flash_square)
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
    lw $v0, 0x0($v1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    sw $t7, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $ra, 0x1C($sp)
3:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 8004EE0C MuzzleFlashUpdate
# WHAT IT DOES: Runs the flash for six frames, staying with the rider.
# HOW: The offset is turned by the matrix of the rider's first body part and
#   added to that part's place.
# Entry: the flash. Exit: nothing.
.section .text.MuzzleFlashUpdate, "ax", @progbits
.globl MuzzleFlashUpdate
MuzzleFlashUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a3, $a0
    lb $t7, 0x36($a0)
    li $at, 0x6
    addiu $t8, $t7, 0x1
    sb $t8, 0x36($a0)
    lb $t9, 0x36($a0)
    nop
    bne $t9, $at, 1f
     nop
    jal ObjectFree
     nop
    b 3f
     lw $ra, 0x14($sp)
1:
    lb $t0, 0x36($a3)
    lui $t4, %hi(riders)
    bgez $t0, 2f
     addiu $t4, $t4, %lo(riders)
    sb $zero, 0x36($a3)
2:
    lhu $t1, 0x10($a3)
    sw $a3, 0x18($sp)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 5
    addu $t2, $t2, $t1
    sll $t2, $t2, 2
    subu $t2, $t2, $t1
    sll $t2, $t2, 2
    addiu $t3, $t2, 0x94
    addu $a0, $t3, $t4
    addiu $a1, $a3, 0x24
    jal TurnPoint
     addiu $a2, $a3, 0x18
    lw $a2, 0x18($sp)
    lui $t7, %hi(riders)
    lhu $t5, 0x10($a2)
    addiu $t7, $t7, %lo(riders)
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $v0, $t6, $t7
    lw $t9, 0xA8($v0)
    lw $t8, 0x18($a2)
    lw $t1, 0x1C($a2)
    addu $t0, $t8, $t9
    sw $t0, 0x18($a2)
    lw $t2, 0xAC($v0)
    lw $t4, 0x20($a2)
    addu $t3, $t1, $t2
    sw $t3, 0x1C($a2)
    lw $t5, 0xB0($v0)
    lui $a0, %hi(scene_draw_list_4)
    lui $a1, %hi(MuzzleFlashDraw)
    addu $t6, $t4, $t5
    addiu $a1, $a1, %lo(MuzzleFlashDraw)
    addiu $a0, $a0, %lo(scene_draw_list_4)
    jal DrawQueueAdd
     sw $t6, 0x20($a2)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004EF24 MuzzleFlashInit
# WHAT IT DOES: Starts the flash and plays the sound of the shot.
# HOW: The flash is on the other side of a rider who stands the other way round.
# Entry: the flash. Exit: nothing.
.section .text.MuzzleFlashInit, "ax", @progbits
.globl MuzzleFlashInit
MuzzleFlashInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t9, 0x10($a0)
    lui $t1, %hi(riders)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    addu $t0, $t0, $t9
    sll $t0, $t0, 2
    subu $t0, $t0, $t9
    li $t6, -0x1
    lui $t7, 0x28                        # 0x00280000
    lui $t8, 0x40                        # 0x00400000
    sll $t0, $t0, 2
    addiu $t1, $t1, %lo(riders)
    sb $t6, 0x36($a0)
    sw $zero, 0x2C($a0)
    sw $t7, 0x28($a0)
    sw $t8, 0x24($a0)
    addu $v0, $t0, $t1
    lw $t2, 0x2FC($v0)
    move $s0, $a0
    andi $t3, $t2, 0x400
    beq $t3, $zero, 1f
     li $a2, 0x7F
    lhu $t6, 0x10($a0)
    subu $t5, $zero, $t8
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    lui $t8, %hi(riders)
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(riders)
    addu $v0, $t7, $t8
    sw $t5, 0x24($a0)
1:
    li $a0, 0x9
    addiu $a1, $v0, 0x1C
    jal SoundRequestOnce
     li $a3, 0x32
    jal MuzzleFlashUpdate
     move $a0, $s0
    lui $a1, %hi(MuzzleFlashUpdate)
    addiu $a1, $a1, %lo(MuzzleFlashUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
