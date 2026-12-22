# The rock a rider drops behind him: it falls, lies on the slope for half a
# minute, and knocks over whoever runs into it.

.set noreorder
.set noat
.set nomacro

# @routine 8004CBC4 RockDraw
# WHAT IT DOES: Draws the rock.
# HOW: A flat square turned to the eye. In its last half second only every other
#   frame.
# Entry: the rock. Exit: nothing.
.section .text.RockDraw, "ax", @progbits
.globl RockDraw
RockDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x88
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x42($a0)
1:
    lh $t8, 0x3A($a1)
    lui $t9, %hi(frames_built)
    slti $at, $t8, 0x1F
    beq $at, $zero, 2f
     addiu $a0, $a1, 0x18
    lh $t9, %lo(frames_built)($t9)
    nop
    andi $t6, $t9, 0x1
    beq $t6, $zero, 5f
     lw $ra, 0x14($sp)
2:
    jal ViewDrawsPoint
     sw $a1, 0x88($sp)
    lw $a1, 0x88($sp)
    beq $v0, $zero, 5f
     lw $ra, 0x14($sp)
    lb $t7, 0x42($a1)
    lui $t8, %hi(xform_identity)
    beq $t7, $zero, 3f
     addiu $t8, $t8, %lo(xform_identity)
    sb $zero, 0x42($a1)
    lw $at, 0x0($t8)
    addiu $a0, $sp, 0x64
    sw $at, 0x0($a0)
    lw $t6, 0x4($t8)
    nop
    sw $t6, 0x4($a0)
    lw $at, 0x8($t8)
    nop
    sw $at, 0x8($a0)
    lw $t6, 0xC($t8)
    nop
    sw $t6, 0xC($a0)
    lw $at, 0x10($t8)
    nop
    sw $at, 0x10($a0)
    lw $t6, 0x14($t8)
    nop
    sw $t6, 0x14($a0)
    lw $at, 0x18($t8)
    nop
    sw $at, 0x18($a0)
    lw $t6, 0x1C($t8)
    nop
    sw $t6, 0x1C($a0)
    lw $t7, 0x18($a1)
    nop
    sw $t7, 0x78($sp)
    lw $t9, 0x1C($a1)
    nop
    sw $t9, 0x7C($sp)
    lw $t8, 0x20($a1)
    sw $a1, 0x88($sp)
    jal MatrixMake
     sw $t8, 0x80($sp)
    lw $a1, 0x88($sp)
    nop
    sw $v0, 0x24($a1)
3:
    lw $t6, 0x24($a1)
    lui $v1, %hi(gfx_next)
    beq $t6, $zero, 4f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t8, %hi(flat_drawing_begin)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    addiu $t8, $t8, %lo(flat_drawing_begin)
    lui $t9, 0x600                       # 0x06000000
    sw $t9, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD50                      # 0xFD500000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t9, 0x30($a1)
    lui $t7, 0x708                       # 0x07080200
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t7, $t7, 0x200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xF550                      # 0xF5500000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x703                       # 0x0703F800
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0xF800
    lui $t7, 0xF300                      # 0xF3000000
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x8                         # 0x00080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t9, 0xF540                      # 0xF5400200
    ori $t9, $t9, 0x200
    ori $t8, $t8, 0x200
    sw $t8, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x3                         # 0x0003C03C
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t9, $t9, 0xC03C
    lui $t7, 0xF200                      # 0xF2000000
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t7, 0x34($a1)
    lui $t8, 0xE800                      # 0xE8000000
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xF500                      # 0xF5000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0x700                       # 0x07000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t8, $t8, 0xC000
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v0)
    lw $t6, 0x24($a1)
    lui $t9, 0x100                       # 0x01000040
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t9, $t9, 0x40
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, %hi(billboard_mtx)
    sw $t9, 0x0($v0)
    lw $t8, %lo(billboard_mtx)($t8)
    lui $t9, %hi(rock_square)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x400                       # 0x0400103F
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    ori $t7, $t7, 0x103F
    addiu $t9, $t9, %lo(rock_square)
    sw $t9, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x6                         # 0x00060200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t6, 0xB106                      # 0xB1060402
    ori $t6, $t6, 0x402
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, %hi(flat_drawing_end)
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    addiu $t6, $t6, %lo(flat_drawing_end)
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
4:
    lw $ra, 0x14($sp)
5:
    addiu $sp, $sp, 0x88
    jr $ra
     nop

# @routine 8004CF28 RockLie
# WHAT IT DOES: Keeps the rock where it lies until somebody hits it or its time is up.
# HOW: Tries all four riders each frame. A pause does not stop its time.
# Entry: the rock. Exit: nothing.
.section .text.RockLie, "ax", @progbits
.globl RockLie
RockLie:
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x3A($a0)
    move $s2, $a0
    beq $v0, $zero, 1f
     addiu $t6, $v0, -0x1
    b 2f
     sh $t6, 0x3A($a0)
1:
    jal ObjectFree
     move $a0, $s2
    b 5f
     lw $ra, 0x2C($sp)
2:
    move $s0, $zero
    addiu $s1, $s2, 0x18
    li $s4, 0x4
    lui $s3, 0x3                         # 0x00030000
    sll $a3, $s0, 16
3:
    sra $t7, $a3, 16
    move $a3, $t7
    move $a0, $s1
    move $a1, $s3
    jal TouchBallRider
     li $a2, 0x400
    beq $v0, $zero, 4f
     addiu $s0, $s0, 0x1
    li $a0, 0x14
    move $a1, $s1
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a0, 0x18($s2)
    lw $a1, 0x1C($s2)
    lw $a2, 0x20($s2)
    jal HitBurstMakeAtPlace
     li $a3, 0x1
    jal ObjectFree
     move $a0, $s2
    b 5f
     lw $ra, 0x2C($sp)
4:
    bne $s0, $s4, 3b
     sll $a3, $s0, 16
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(RockDraw)
    addiu $a1, $a1, %lo(RockDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s2
    lw $ra, 0x2C($sp)
5:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004D018 RockFall
# WHAT IT DOES: Lets the rock fall until it lies on the slope.
# HOW: Its owner is spared for the first second. Touching the ground it goes over
#   to RockLie.
# Entry: the rock. Exit: nothing.
.section .text.RockFall, "ax", @progbits
.globl RockFall
RockFall:
    addiu $sp, $sp, -0x30
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    sw $s2, 0x20($sp)
    move $s2, $a0
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    bne $t6, $zero, 5f
     sw $s0, 0x18($sp)
    lw $v0, 0x2C($a0)
    lw $t7, 0x1C($a0)
    addiu $t9, $v0, -0x6000
    addu $t8, $t7, $v0
    sw $t8, 0x1C($a0)
    sw $t9, 0x2C($a0)
    lw $a2, 0x20($s2)
    lw $a1, 0x18($s2)
    lh $a0, 0x40($a0)
    jal GroundCellFind
     nop
    sh $v0, 0x40($s2)
    lh $a0, 0x40($s2)
    lw $a1, 0x18($s2)
    lw $a2, 0x20($s2)
    jal GroundHeight
     nop
    lw $t0, 0x1C($s2)
    lui $s4, 0x3                         # 0x00030000
    addu $t1, $v0, $s4
    slt $at, $t0, $t1
    beq $at, $zero, 1f
     addu $t2, $v0, $s4
    lui $a1, %hi(RockLie)
    sw $t2, 0x1C($s2)
    addiu $a1, $a1, %lo(RockLie)
    jal ObjectSetUpdate
     move $a0, $s2
1:
    move $s0, $zero
    li $s3, 0x4
2:
    lhu $t3, 0x10($s2)
    addiu $s1, $s2, 0x18
    bne $s0, $t3, 3f
     move $a0, $s1
    lh $t4, 0x38($s2)
    nop
    bne $t4, $zero, 4f
3:
     sll $a3, $s0, 16
    sra $t5, $a3, 16
    move $a3, $t5
    move $a1, $s4
    jal TouchBallRider
     li $a2, 0x400
    beq $v0, $zero, 4f
     li $a0, 0x14
    move $a1, $s1
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lw $a0, 0x18($s2)
    lw $a1, 0x1C($s2)
    lw $a2, 0x20($s2)
    jal HitBurstMakeAtPlace
     li $a3, 0x1
    jal ObjectFree
     move $a0, $s2
    b 6f
     lw $ra, 0x2C($sp)
4:
    addiu $s0, $s0, 0x1
    bne $s0, $s3, 2b
     nop
    lh $v0, 0x38($s2)
    nop
    beq $v0, $zero, 5f
     addiu $t6, $v0, -0x1
    sh $t6, 0x38($s2)
5:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(RockDraw)
    addiu $a1, $a1, %lo(RockDraw)
    addiu $a0, $a0, %lo(scene_draw_list_1)
    jal DrawQueueAdd
     move $a2, $s2
    lw $ra, 0x2C($sp)
6:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8004D184 RockInit
# WHAT IT DOES: Drops a rock behind the rider in arg.
# HOW: It starts at the tenth part of his body with a small hop, and lasts half a
#   minute.
# Entry: the rock; arg is the rider. Exit: nothing.
.section .text.RockInit, "ax", @progbits
.globl RockInit
RockInit:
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
    li $t6, 0x3C
    li $t7, 0x708
    lui $t8, 0x3                         # 0x00030000
    sll $t0, $t0, 2
    addiu $t1, $t1, %lo(riders)
    sh $t6, 0x38($a0)
    sh $t7, 0x3A($a0)
    sw $t8, 0x2C($a0)
    addu $v0, $t0, $t1
    lw $t2, 0x1C8($v0)
    move $s0, $a0
    sw $t2, 0x18($a0)
    lw $t3, 0x1CC($v0)
    addiu $a1, $s0, 0x18
    sw $t3, 0x1C($a0)
    lw $t4, 0x1D0($v0)
    li $a2, 0x7F
    sw $t4, 0x20($a0)
    li $a0, 0x6A
    jal SoundRequestOnce
     li $a3, 0x32
    lhu $t5, 0x10($s0)
    lui $t7, %hi(riders+0x502)
    sll $t6, $t5, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 5
    addu $t6, $t6, $t5
    sll $t6, $t6, 2
    subu $t6, $t6, $t5
    sll $t6, $t6, 2
    addu $t7, $t7, $t6
    lh $t7, %lo(riders+0x502)($t7)
    lui $a0, %hi(loaded_blocks+0x38)
    sh $t7, 0x40($s0)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x2
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    jal RockFall
     move $a0, $s0
    lui $a1, %hi(RockFall)
    addiu $a1, $a1, %lo(RockFall)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
