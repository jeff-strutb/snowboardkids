# What a rider throws up on landing: sixteen specks that fly outwards.

.set noreorder
.set noat
.set nomacro

# @routine 8004EFF8 LandingSpeckDraw
# WHAT IT DOES: Draws a speck into the current view.
# HOW: The matrix is made on the first view that sees it and kept for the others.
# Entry: the speck. Exit: nothing.
.section .text.LandingSpeckDraw, "ax", @progbits
.globl LandingSpeckDraw
LandingSpeckDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x98
    sw $ra, 0x14($sp)
    beq $t6, $zero, 1f
     move $a1, $a0
    li $t7, 0x1
    sb $t7, 0x4E($a0)
1:
    addiu $a0, $a1, 0x18
    jal ViewDrawsPoint
     sw $a1, 0x98($sp)
    lw $a1, 0x98($sp)
    beq $v0, $zero, 4f
     lw $ra, 0x14($sp)
    lbu $t8, 0x4E($a1)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    sb $zero, 0x4E($a1)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x74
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
    sw $t8, 0x88($sp)
    lw $t6, 0x1C($a1)
    nop
    sw $t6, 0x8C($sp)
    lw $t9, 0x20($a1)
    sw $a1, 0x98($sp)
    jal MatrixMake
     sw $t9, 0x90($sp)
    lw $a1, 0x98($sp)
    nop
    sw $v0, 0x34($a1)
2:
    lw $t7, 0x34($a1)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t9, %hi(puff_setup_dl)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t9, $t9, %lo(puff_setup_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0xFA00                      # 0xFA000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    sw $t8, 0x0($v0)
    lh $t6, 0x38($a1)
    li $at, -0x100
    andi $t9, $t6, 0xFF
    or $t7, $t9, $at
    sw $t7, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0xFD50                      # 0xFD500000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $t6, 0x0($v0)
    lw $t9, 0x3C($a1)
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
    lui $ra, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $ra, 0x0($v0)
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
    lw $t8, 0x40($a1)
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
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    ori $t6, $t6, 0xC000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x102                       # 0x01020040
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    ori $t6, $t6, 0x40
    sw $t6, 0x0($v0)
    lw $t9, 0x34($a1)
    lui $t8, 0x100                       # 0x01000040
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x40
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t6, %hi(billboard_mtx)
    sw $t8, 0x0($v0)
    lw $t6, %lo(billboard_mtx)($t6)
    lui $t8, %hi(landing_speck_square)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x400                       # 0x0400103F
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x103F
    addiu $t8, $t8, %lo(landing_speck_square)
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x6                         # 0x00060200
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    lui $t9, 0xB106                      # 0xB1060402
    ori $t9, $t9, 0x402
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v0)
    sw $t9, 0x0($v0)
3:
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x98
    jr $ra
     nop

# @routine 8004F33C LandingSpeckUpdate
# WHAT IT DOES: Runs a speck: waits, flies, falls and fades.
# HOW: Each frame a quarter less upward speed and 0x10 less alpha; gone at
#   none.
# Entry: the speck. Exit: nothing.
.section .text.LandingSpeckUpdate, "ax", @progbits
.globl LandingSpeckUpdate
LandingSpeckUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    bne $t6, $zero, 2f
     move $a2, $a0
    lh $v0, 0x32($a0)
    nop
    beq $v0, $zero, 1f
     addiu $t7, $v0, -0x1
    b 4f
     sh $t7, 0x32($a0)
1:
    lw $t8, 0x18($a2)
    lw $t9, 0x24($a2)
    lh $t7, 0x38($a2)
    addu $t0, $t8, $t9
    lw $v0, 0x28($a2)
    addiu $t8, $t7, -0x10
    lw $t1, 0x1C($a2)
    lw $t3, 0x20($a2)
    lw $t4, 0x2C($a2)
    sh $t8, 0x38($a2)
    lh $t9, 0x38($a2)
    addiu $t6, $v0, -0x4000
    addu $t2, $t1, $v0
    addu $t5, $t3, $t4
    sw $t0, 0x18($a2)
    sw $t2, 0x1C($a2)
    sw $t5, 0x20($a2)
    bgtz $t9, 2f
     sw $t6, 0x28($a2)
    jal ObjectFree
     move $a0, $a2
    b 5f
     lw $ra, 0x14($sp)
2:
    lh $v0, 0x30($a2)
    lui $a0, %hi(scene_draw_list_7)
    bne $v0, $zero, 3f
     addiu $a0, $a0, %lo(scene_draw_list_7)
    addiu $t0, $v0, 0x1
    sh $t0, 0x30($a2)
3:
    lui $a1, %hi(LandingSpeckDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(LandingSpeckDraw)
4:
    lw $ra, 0x14($sp)
5:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004F3FC LandingSpeckInit
# WHAT IT DOES: Starts a speck at its rider's feet.
# HOW: Its number gives a direction, by which one start and one speed are
#   turned. It waits up to three frames. On ground 0 it starts higher.
# Entry: the speck. Exit: nothing.
.section .text.LandingSpeckInit, "ax", @progbits
.globl LandingSpeckInit
LandingSpeckInit:
    addiu $sp, $sp, -0x68
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    li $t6, 0xFF
    move $s0, $a0
    jal RandomDraw
     sh $t6, 0x38($a0)
    andi $t7, $v0, 0x3
    sh $t7, 0x32($s0)
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lhu $t8, 0x10($s0)
    lui $a1, %hi(ground_images)
    sll $t9, $t8, 1
    addu $a1, $a1, $t9
    lhu $a1, %lo(ground_images)($a1)
    move $a0, $v0
    addiu $a2, $s0, 0x3C
    jal SpriteFind
     addiu $a3, $s0, 0x40
    lbu $t0, 0x4F($s0)
    lui $t2, %hi(riders)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 5
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t2, $t2, %lo(riders)
    addu $v0, $t1, $t2
    lw $t3, 0x28($v0)
    lbu $t7, 0x4D($s0)
    sw $t3, 0x18($s0)
    lw $t4, 0x2C($v0)
    lui $t9, %hi(speck_directions)
    sw $t4, 0x1C($s0)
    lw $t5, 0x30($v0)
    addiu $t9, $t9, %lo(speck_directions)
    sll $t8, $t7, 2
    addu $v1, $t8, $t9
    sw $t5, 0x20($s0)
    lh $a2, 0x2($v1)
    lh $a1, 0x0($v1)
    jal TurnXY
     addiu $a0, $sp, 0x3C
    lui $a1, %hi(speck_start)
    addiu $a1, $a1, %lo(speck_start)
    addiu $a0, $sp, 0x3C
    jal TurnPoint
     addiu $a2, $sp, 0x30
    lw $t0, 0x18($s0)
    lw $t1, 0x30($sp)
    lw $t3, 0x1C($s0)
    addu $t2, $t0, $t1
    sw $t2, 0x18($s0)
    lw $t4, 0x34($sp)
    lw $t6, 0x20($s0)
    addu $t5, $t3, $t4
    sw $t5, 0x1C($s0)
    lw $t7, 0x38($sp)
    lui $a1, %hi(speck_speed)
    addu $t8, $t6, $t7
    sw $t8, 0x20($s0)
    addiu $a1, $a1, %lo(speck_speed)
    addiu $a0, $sp, 0x3C
    jal TurnPoint
     addiu $a2, $s0, 0x24
    lhu $t9, 0x10($s0)
    nop
    bne $t9, $zero, 1f
     nop
    lw $t0, 0x1C($s0)
    lui $at, 0x6                         # 0x00060000
    addu $t1, $t0, $at
    sw $t1, 0x1C($s0)
1:
    jal LandingSpeckUpdate
     move $a0, $s0
    lui $a1, %hi(LandingSpeckUpdate)
    addiu $a1, $a1, %lo(LandingSpeckUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 8004F55C LandingSprayMake
# WHAT IT DOES: Makes the spray and the sound of a landing.
# HOW: Sixteen specks, one to each direction. Ground of kind 1 has a sound of
#   its own, kind 4 makes nothing.
# Entry: the rider's number, the ground's number. Exit: nothing.
.section .text.LandingSprayMake, "ax", @progbits
.globl LandingSprayMake
LandingSprayMake:
    addiu $sp, $sp, -0x30
    sw $s3, 0x24($sp)
    sll $s3, $a0, 16
    sra $t6, $s3, 16
    sw $ra, 0x2C($sp)
    sw $a0, 0x30($sp)
    sll $t7, $a1, 16
    sra $a0, $t7, 16
    move $s3, $t6
    sw $s4, 0x28($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal GroundSprayKind
     sw $a1, 0x34($sp)
    li $at, 0x4
    beq $v0, $at, 5f
     move $s4, $v0
    li $at, 0x1
    bne $v0, $at, 1f
     li $a0, 0x11
    sll $t9, $s3, 2
    subu $t9, $t9, $s3
    sll $t9, $t9, 5
    addu $t9, $t9, $s3
    sll $t9, $t9, 2
    subu $t9, $t9, $s3
    sll $t9, $t9, 2
    lui $t1, %hi(riders)
    addiu $t1, $t1, %lo(riders)
    addiu $t0, $t9, 0x1C
    addu $a1, $t0, $t1
    li $a0, 0x12
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    b 2f
     nop
1:
    sll $t2, $s3, 2
    subu $t2, $t2, $s3
    sll $t2, $t2, 5
    addu $t2, $t2, $s3
    sll $t2, $t2, 2
    subu $t2, $t2, $s3
    sll $t2, $t2, 2
    lui $t4, %hi(riders)
    addiu $t4, $t4, %lo(riders)
    addiu $t3, $t2, 0x1C
    addu $a1, $t3, $t4
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
2:
    lui $s1, %hi(LandingSpeckInit)
    addiu $s1, $s1, %lo(LandingSpeckInit)
    move $s0, $zero
    li $s2, 0x10
    move $a0, $s1
3:
    li $a1, 0x5
    li $a2, 0x2
    jal ObjectMakeRawWithArg
     move $a3, $s4
    beq $v0, $zero, 4f
     nop
    sb $s3, 0x4F($v0)
    sb $s0, 0x4D($v0)
4:
    addiu $s0, $s0, 0x1
    bne $s0, $s2, 3b
     move $a0, $s1
5:
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30
