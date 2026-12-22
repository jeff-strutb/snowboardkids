# The glints of trick_glints.c for other tricks: the same but for the palette.

.set noreorder
.set noat
.set nomacro

# @routine 8005098C SecondGlintsDraw
# WHAT IT DOES: Draws the two glints into the current view, with a palette of
#   their own.
# HOW: The matrices are made on the first view that sees the first glint and
#   kept for the others. Four frames to an image, a 16 by 16 one.
# Entry: the glints. Exit: nothing.
.section .text.SecondGlintsDraw, "ax", @progbits
.globl SecondGlintsDraw
SecondGlintsDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0xB8
    sw $s0, 0x20($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x24($sp)
    li $t7, 0x1
    sb $t7, 0x50($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 3f
     lw $ra, 0x24($sp)
    lb $t8, 0x50($s0)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x50($s0)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x98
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
    sw $t8, 0xAC($sp)
    lw $t6, 0x1C($s0)
    nop
    sw $t6, 0xB0($sp)
    lw $t9, 0x20($s0)
    jal MatrixMake
     sw $t9, 0xB4($sp)
    lw $t7, 0x24($s0)
    sw $v0, 0x48($s0)
    sw $t7, 0xAC($sp)
    lw $t8, 0x28($s0)
    addiu $a0, $sp, 0x98
    sw $t8, 0xB0($sp)
    lw $t6, 0x2C($s0)
    jal MatrixMake
     sw $t6, 0xB4($sp)
    sw $v0, 0x4C($s0)
2:
    lw $t9, 0x4C($s0)
    lui $a0, %hi(loaded_blocks+0x38)
    beq $t9, $zero, 3f
     lw $ra, 0x24($sp)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lb $a1, 0x51($s0)
    addiu $t6, $sp, 0x90
    sra $t7, $a1, 2
    addiu $a1, $t7, 0x39
    andi $t8, $a1, 0xFFFF
    move $a1, $t8
    sw $t6, 0x10($sp)
    move $a0, $v0
    li $a2, 0x12
    jal SpriteFindRecoloured
     addiu $a3, $sp, 0x94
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
    lw $t7, 0x94($sp)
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
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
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
    lw $t9, 0x90($sp)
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
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC000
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
    lw $t6, 0x48($s0)
    lui $t7, 0x100                       # 0x01000040
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x40
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t8, %hi(billboard_mtx)
    sw $t7, 0x0($v0)
    lw $t8, %lo(billboard_mtx)($t8)
    lui $t9, 0x400                       # 0x0400103F
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t5, %hi(second_glint_square)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    addiu $t5, $t5, %lo(second_glint_square)
    ori $t9, $t9, 0x103F
    sw $t9, 0x0($v0)
    sw $t5, 0x4($v0)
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
    lui $t7, 0x102                       # 0x01020040
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x40
    sw $t7, 0x0($v0)
    lw $t8, 0x4C($s0)
    lui $t9, 0x100                       # 0x01000040
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x40
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t7, %hi(billboard_mtx)
    sw $t9, 0x0($v0)
    lw $t7, %lo(billboard_mtx)($t7)
    lui $t6, 0x400                       # 0x0400103F
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0x103F
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t5, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x6                         # 0x00060200
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    lui $t7, 0xB106                      # 0xB1060402
    ori $t7, $t7, 0x402
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $ra, 0x24($sp)
3:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0xB8

# @routine 80050D84 SecondGlintsUpdate
# WHAT IT DOES: Runs the glints for 24 frames, moving with the rider.
# HOW: Their offsets stay as they were at the start.
# Entry: the glints. Exit: nothing.
.section .text.SecondGlintsUpdate, "ax", @progbits
.globl SecondGlintsUpdate
SecondGlintsUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lhu $t9, 0x10($a0)
    lb $t7, 0x51($a0)
    sll $t0, $t9, 2
    subu $t0, $t0, $t9
    sll $t0, $t0, 5
    addu $t0, $t0, $t9
    sll $t0, $t0, 2
    lui $t1, %hi(riders)
    subu $t0, $t0, $t9
    sll $t0, $t0, 2
    addiu $t1, $t1, %lo(riders)
    addiu $t8, $t7, 0x1
    sb $t8, 0x51($a0)
    addu $v0, $t0, $t1
    lw $t3, 0x28($v0)
    lw $t2, 0x30($a0)
    lw $t5, 0x34($a0)
    addu $t4, $t2, $t3
    sw $t4, 0x18($a0)
    lw $t6, 0x2C($v0)
    lw $t8, 0x38($a0)
    addu $t7, $t5, $t6
    sw $t7, 0x1C($a0)
    lw $t9, 0x30($v0)
    lw $t1, 0x3C($a0)
    addu $t0, $t8, $t9
    sw $t0, 0x20($a0)
    lw $t2, 0x28($v0)
    lw $t4, 0x40($a0)
    addu $t3, $t1, $t2
    sw $t3, 0x24($a0)
    lw $t5, 0x2C($v0)
    lw $t7, 0x44($a0)
    addu $t6, $t4, $t5
    sw $t6, 0x28($a0)
    lw $t8, 0x30($v0)
    lb $t0, 0x51($a0)
    li $at, 0x18
    addu $t9, $t7, $t8
    bne $t0, $at, 1f
     sw $t9, 0x2C($a0)
    jal ObjectFree
     nop
    b 3f
     lw $ra, 0x14($sp)
1:
    lb $t1, 0x51($a2)
    lui $a0, %hi(scene_draw_list_4)
    bgez $t1, 2f
     addiu $a0, $a0, %lo(scene_draw_list_4)
    sb $zero, 0x51($a2)
2:
    lui $a1, %hi(SecondGlintsDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(SecondGlintsDraw)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80050E80 SecondGlintsInit
# WHAT IT DOES: Starts the glints at the two ends of one edge of the board.
# HOW: The edge depends on which way round the rider stands.
# Entry: the glints. Exit: nothing.
.section .text.SecondGlintsInit, "ax", @progbits
.globl SecondGlintsInit
SecondGlintsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t7, 0x10($a0)
    lui $t9, %hi(riders)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 5
    addu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    li $t6, -0x1
    sll $t8, $t8, 2
    addiu $t9, $t9, %lo(riders)
    sb $t6, 0x51($a0)
    addu $v0, $t8, $t9
    lw $t0, 0x2FC($v0)
    nop
    andi $t1, $t0, 0x400
    beq $t1, $zero, 1f
     nop
    lw $t2, 0x4A0($v0)
    lw $t3, 0x28($v0)
    nop
    subu $t4, $t2, $t3
    sw $t4, 0x30($a0)
    lw $t6, 0x2C($v0)
    lw $t5, 0x4A4($v0)
    nop
    subu $t7, $t5, $t6
    sw $t7, 0x34($a0)
    lw $t9, 0x30($v0)
    lw $t8, 0x4A8($v0)
    nop
    subu $t0, $t8, $t9
    sw $t0, 0x38($a0)
    lw $t2, 0x28($v0)
    lw $t1, 0x4B8($v0)
    nop
    subu $t3, $t1, $t2
    sw $t3, 0x3C($a0)
    lw $t5, 0x2C($v0)
    lw $t4, 0x4BC($v0)
    nop
    subu $t6, $t4, $t5
    sw $t6, 0x40($a0)
    lw $t8, 0x30($v0)
    lw $t7, 0x4C0($v0)
    nop
    subu $t9, $t7, $t8
    b 2f
     sw $t9, 0x44($a0)
1:
    lw $t0, 0x4AC($v0)
    lw $t1, 0x28($v0)
    nop
    subu $t2, $t0, $t1
    sw $t2, 0x30($a0)
    lw $t4, 0x2C($v0)
    lw $t3, 0x4B0($v0)
    nop
    subu $t5, $t3, $t4
    sw $t5, 0x34($a0)
    lw $t7, 0x30($v0)
    lw $t6, 0x4B4($v0)
    nop
    subu $t8, $t6, $t7
    sw $t8, 0x38($a0)
    lw $t0, 0x28($v0)
    lw $t9, 0x4C4($v0)
    nop
    subu $t1, $t9, $t0
    sw $t1, 0x3C($a0)
    lw $t3, 0x2C($v0)
    lw $t2, 0x4C8($v0)
    nop
    subu $t4, $t2, $t3
    sw $t4, 0x40($a0)
    lw $t6, 0x30($v0)
    lw $t5, 0x4CC($v0)
    nop
    subu $t7, $t5, $t6
    sw $t7, 0x44($a0)
2:
    jal SecondGlintsUpdate
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $a1, %hi(SecondGlintsUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SecondGlintsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
