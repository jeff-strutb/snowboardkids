# The pieces ice and snow fly into: flat pictures that turn towards the eye,
# thrown out eight ways.

.set noreorder
.set noat
.set nomacro

# @routine 8005FBA8 PieceDrawIce
# WHAT IT DOES: Draws a piece of ice.
# HOW: Its place's matrix, then the one that turns it to the eye; a 32 by 32
#   picture of 16 colours on a square.
# Entry: the piece. Exit: nothing.
.section .text.PieceDrawIce, "ax", @progbits
.globl PieceDrawIce
PieceDrawIce:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x56($a0)
1:
    lbu $t8, 0x56($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x56($a1)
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
    lui $t9, %hi(piece_ice_setup_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(piece_ice_setup_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lh $t6, 0x54($a1)
    lui $ra, 0xE600                      # 0xE6000000
    sra $t9, $t6, 2
    sll $t7, $t9, 2
    addu $t8, $a1, $t7
    lw $t6, 0x38($t8)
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
    lui $t8, 0x70F                       # 0x070FF400
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0xF400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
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
    lui $t8, 0xF540                      # 0xF5400400
    ori $t8, $t8, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x7                         # 0x0007C07C
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC07C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lh $t7, 0x54($a1)
    nop
    sra $t8, $t7, 2
    sll $t6, $t8, 2
    addu $t9, $a1, $t6
    lw $t7, 0x28($t9)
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
    lui $t7, %hi(piece_corners)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x0400103F
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x103F
    addiu $t7, $t7, %lo(piece_corners)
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

# @routine 8005FED0 PieceDrawSnow
# WHAT IT DOES: Draws a piece of snow.
# HOW: As PieceDrawIce, with the render mode of a cut-out picture.
# Entry: the piece. Exit: nothing.
.section .text.PieceDrawSnow, "ax", @progbits
.globl PieceDrawSnow
PieceDrawSnow:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x56($a0)
1:
    lbu $t8, 0x56($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x56($a1)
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
    lui $t9, %hi(piece_snow_setup_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(piece_snow_setup_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lh $t6, 0x54($a1)
    lui $ra, 0xE600                      # 0xE6000000
    sra $t9, $t6, 2
    sll $t7, $t9, 2
    addu $t8, $a1, $t7
    lw $t6, 0x38($t8)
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
    lui $t8, 0x70F                       # 0x070FF400
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0xF400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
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
    lui $t8, 0xF540                      # 0xF5400400
    ori $t8, $t8, 0x400
    ori $t6, $t6, 0x200
    sw $t6, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x7                         # 0x0007C07C
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xC07C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFD10                      # 0xFD100000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t9, 0x0($v0)
    lh $t7, 0x54($a1)
    nop
    sra $t8, $t7, 2
    sll $t6, $t8, 2
    addu $t9, $a1, $t6
    lw $t7, 0x28($t9)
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
    lui $t7, %hi(piece_corners)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x400                       # 0x0400103F
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0x103F
    addiu $t7, $t7, %lo(piece_corners)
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

# @routine 800601F8 PieceFly
# WHAT IT DOES: Flies a piece for 16 frames.
# HOW: Falls half a unit faster each frame. Ice goes on the list of see-through
#   things, snow on the common one.
# Entry: the piece. Exit: nothing.
.section .text.PieceFly, "ax", @progbits
.globl PieceFly
PieceFly:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 1f
     move $a2, $a0
    lw $t7, 0x18($a0)
    lw $t8, 0x48($a0)
    lh $t6, 0x54($a0)
    addu $t9, $t7, $t8
    addiu $t7, $t6, 0x1
    lw $v0, 0x4C($a0)
    sh $t7, 0x54($a0)
    lw $t0, 0x1C($a0)
    lw $t2, 0x20($a0)
    lw $t3, 0x50($a0)
    lh $t8, 0x54($a0)
    li $at, -0x8000
    addu $t5, $v0, $at
    addu $t1, $t0, $v0
    addu $t4, $t2, $t3
    slti $at, $t8, 0x10
    sw $t9, 0x18($a0)
    sw $t1, 0x1C($a0)
    sw $t4, 0x20($a0)
    bne $at, $zero, 1f
     sw $t5, 0x4C($a0)
    jal ObjectFree
     nop
    b 3f
     lw $ra, 0x14($sp)
1:
    lbu $t9, 0x57($a2)
    lui $a0, %hi(scene_draw_list_2)
    bne $t9, $zero, 2f
     addiu $a0, $a0, %lo(scene_draw_list_2)
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(PieceDrawIce)
    addiu $a1, $a1, %lo(PieceDrawIce)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_7)
    b 3f
     lw $ra, 0x14($sp)
2:
    lui $a1, %hi(PieceDrawSnow)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(PieceDrawSnow)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800602BC PieceInit
# WHAT IT DOES: Sets a piece up and runs it for the first time.
# HOW: Its speed from the table by arg, its four pictures by kind.
# Entry: the piece. Exit: nothing.
.section .text.PieceInit, "ax", @progbits
.globl PieceInit
PieceInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lhu $t6, 0x10($a0)
    lui $t8, %hi(piece_speeds)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addiu $t8, $t8, %lo(piece_speeds)
    sh $zero, 0x54($a0)
    addu $t9, $t7, $t8
    lw $at, 0x0($t9)
    lbu $t2, 0x57($a0)
    sw $at, 0x48($a0)
    lw $t1, 0x4($t9)
    move $s0, $a0
    sw $t1, 0x4C($a0)
    lw $at, 0x8($t9)
    bne $t2, $zero, 1f
     sw $at, 0x50($a0)
    lui $s1, %hi(loaded_blocks)
    addiu $s1, $s1, %lo(loaded_blocks)
    lh $a0, 0x38($s1)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x27
    addiu $a2, $s0, 0x38
    jal SpriteFind
     addiu $a3, $s0, 0x28
    lh $a0, 0x38($s1)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x28
    addiu $a2, $s0, 0x3C
    jal SpriteFind
     addiu $a3, $s0, 0x2C
    lh $a0, 0x38($s1)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x29
    addiu $a2, $s0, 0x40
    jal SpriteFind
     addiu $a3, $s0, 0x30
    lh $a0, 0x38($s1)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x2A
    addiu $a2, $s0, 0x44
    jal SpriteFind
     addiu $a3, $s0, 0x34
    b 2f
     nop
1:
    lui $s1, %hi(loaded_blocks)
    addiu $s1, $s1, %lo(loaded_blocks)
    lh $a0, 0x38($s1)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x2B
    addiu $a2, $s0, 0x38
    jal SpriteFind
     addiu $a3, $s0, 0x28
    lh $a0, 0x38($s1)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x2C
    addiu $a2, $s0, 0x3C
    jal SpriteFind
     addiu $a3, $s0, 0x2C
    lh $a0, 0x38($s1)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x2D
    addiu $a2, $s0, 0x40
    jal SpriteFind
     addiu $a3, $s0, 0x30
    lh $a0, 0x38($s1)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x2E
    addiu $a2, $s0, 0x44
    jal SpriteFind
     addiu $a3, $s0, 0x34
2:
    jal PieceFly
     move $a0, $s0
    lui $a1, %hi(PieceFly)
    addiu $a1, $a1, %lo(PieceFly)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80060454 PieceMakeIce
# WHAT IT DOES: Throws one piece of ice.
# HOW: Pool 5, priority 0x1E.
# Entry: where, which of the eight. Exit: nothing.
.section .text.PieceMakeIce, "ax", @progbits
.globl PieceMakeIce
PieceMakeIce:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(PieceInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(PieceInit)
    li $a2, 0x1E
    jal ObjectMakeRaw
     li $a1, 0x5
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    sb $zero, 0x57($v0)
    lh $t6, 0x26($sp)
    nop
    sh $t6, 0x10($v0)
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

# @routine 800604CC PieceMakeSnow
# WHAT IT DOES: Throws one piece of snow.
# HOW: As PieceMakeIce, of the other kind.
# Entry: where, which of the eight. Exit: nothing.
.section .text.PieceMakeSnow, "ax", @progbits
.globl PieceMakeSnow
PieceMakeSnow:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(PieceInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(PieceInit)
    li $a2, 0x1E
    jal ObjectMakeRaw
     li $a1, 0x5
    beq $v0, $zero, 1f
     li $t6, 0x1
    sb $t6, 0x57($v0)
    lh $t7, 0x26($sp)
    nop
    sh $t7, 0x10($v0)
    lw $t8, 0x18($sp)
    nop
    sw $t8, 0x18($v0)
    lw $t9, 0x1C($sp)
    nop
    sw $t9, 0x1C($v0)
    lw $t0, 0x20($sp)
    nop
    sw $t0, 0x20($v0)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
