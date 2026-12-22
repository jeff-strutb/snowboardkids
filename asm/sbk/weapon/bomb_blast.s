# The blast of a bomb: a ball that grows, fades, and throws whoever it
# touches.

.set noreorder
.set noat
.set nomacro

# @routine 80061DE8 BombBlastDraw
# WHAT IT DOES: Draws the blast.
# HOW: The model takes its alpha from the primitive colour.
# Entry: the blast. Exit: nothing.
.section .text.BombBlastDraw, "ax", @progbits
.globl BombBlastDraw
BombBlastDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x50
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x4E($a0)
1:
    lbu $t8, 0x4E($s0)
    addiu $a0, $s0, 0x18
    beq $t8, $zero, 2f
     nop
    jal MatrixMake
     sb $zero, 0x4E($s0)
    sw $v0, 0x44($s0)
2:
    lw $t9, 0x44($s0)
    lui $a1, %hi(gfx_next)
    beq $t9, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t2, 0xE700                      # 0xE7000000
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    sw $t2, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t4, 0xBC00                      # 0xBC000806
    addiu $t3, $v1, 0x8
    sw $t3, 0x0($a1)
    ori $t4, $t4, 0x806
    lui $a0, %hi(course_things_model_block)
    sw $t4, 0x0($v1)
    lh $a0, %lo(course_things_model_block)($a0)
    jal MemoryAddress
     sw $v1, 0x24($sp)
    lw $a2, 0x24($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t6, 0xBC00                      # 0xBC000C06
    addiu $t5, $v1, 0x8
    sw $t5, 0x0($a1)
    ori $t6, $t6, 0xC06
    lui $a0, %hi(course_things_pictures_block)
    sw $t6, 0x0($v1)
    lh $a0, %lo(course_things_pictures_block)($a0)
    jal MemoryAddress
     sw $v1, 0x20($sp)
    lw $t0, 0x20($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t0)
    lw $v1, 0x0($a1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v1)
    lw $t9, 0x44($s0)
    lui $t2, 0xFA00                      # 0xFA000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    li $at, -0x100
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($a1)
    sw $t2, 0x0($v1)
    lh $t3, 0x4A($s0)
    lui $t8, 0x200                       # 0x02000000
    andi $t4, $t3, 0xFF
    or $t5, $t4, $at
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    addiu $t8, $t8, 0x35F8
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
3:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80061F38 BombBlastUpdate
# WHAT IT DOES: Grows the blast, hits the riders in it, fades it and ends it.
# HOW: Four 64ths bigger each frame up to 52; above 32 it fades. While its alpha
#   is above 0x70 each rider within 72 units times its size is hit, mark 0x80,
#   and hit_by gets arg.
# Entry: the blast. Exit: hit_by of the riders hit.
.section .text.BombBlastUpdate, "ax", @progbits
.globl BombBlastUpdate
BombBlastUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x60
    sw $s0, 0x18($sp)
    move $s0, $a0
    bne $t6, $zero, 16f
     sw $ra, 0x1C($sp)
    lh $t7, 0x48($a0)
    addiu $a0, $a0, 0x18
    addiu $t8, $t7, 0x100
    sh $t8, 0x30($a0)
    lh $a1, 0x48($s0)
    jal TurnY
     nop
    lh $v0, 0x4C($s0)
    lh $t9, 0x18($s0)
    lh $t2, 0x1A($s0)
    multu $t9, $v0
    lh $t5, 0x1C($s0)
    lh $t8, 0x1E($s0)
    addiu $a0, $s0, 0x38
    li $a2, 0x80
    move $a3, $zero
    mflo $t0
    bgez $t0, 1f
     sra $t1, $t0, 6
    addiu $at, $t0, 0x3F
    sra $t1, $at, 6
1:
    multu $t2, $v0
    sh $t1, 0x18($s0)
    lh $t1, 0x20($s0)
    mflo $t3
    bgez $t3, 2f
     sra $t4, $t3, 6
    addiu $at, $t3, 0x3F
    sra $t4, $at, 6
2:
    multu $t5, $v0
    sh $t4, 0x1A($s0)
    lh $t4, 0x22($s0)
    mflo $t6
    bgez $t6, 3f
     sra $t7, $t6, 6
    addiu $at, $t6, 0x3F
    sra $t7, $at, 6
3:
    multu $t8, $v0
    sh $t7, 0x1C($s0)
    lh $t7, 0x24($s0)
    mflo $t9
    bgez $t9, 4f
     sra $t0, $t9, 6
    addiu $at, $t9, 0x3F
    sra $t0, $at, 6
4:
    multu $t1, $v0
    sh $t0, 0x1E($s0)
    lh $t0, 0x26($s0)
    mflo $t2
    bgez $t2, 5f
     sra $t3, $t2, 6
    addiu $at, $t2, 0x3F
    sra $t3, $at, 6
5:
    multu $t4, $v0
    sh $t3, 0x20($s0)
    lh $t3, 0x28($s0)
    mflo $t5
    bgez $t5, 6f
     sra $t6, $t5, 6
    addiu $at, $t5, 0x3F
    sra $t6, $at, 6
6:
    multu $t7, $v0
    sh $t6, 0x22($s0)
    addiu $t6, $v0, 0x4
    mflo $t8
    bgez $t8, 7f
     sra $t9, $t8, 6
    addiu $at, $t8, 0x3F
    sra $t9, $at, 6
7:
    multu $t0, $v0
    sh $t9, 0x24($s0)
    mflo $t1
    bgez $t1, 8f
     sra $t2, $t1, 6
    addiu $at, $t1, 0x3F
    sra $t2, $at, 6
8:
    multu $t3, $v0
    sh $t2, 0x26($s0)
    mflo $t4
    bgez $t4, 9f
     sra $t5, $t4, 6
    addiu $at, $t4, 0x3F
    sra $t5, $at, 6
9:
    li $at, 0x34
    beq $v0, $at, 10f
     sh $t5, 0x28($s0)
    sh $t6, 0x4C($s0)
    lh $v0, 0x4C($s0)
    nop
10:
    slti $at, $v0, 0x21
    bne $at, $zero, 11f
     nop
    lh $t7, 0x4A($s0)
    nop
    addiu $t8, $t7, -0x10
    sh $t8, 0x4A($s0)
11:
    lh $t9, 0x4A($s0)
    nop
    slti $at, $t9, 0x71
    bne $at, $zero, 16f
     nop
    lh $a1, 0x4C($s0)
    sw $a0, 0x24($sp)
    sll $t0, $a1, 3
    addu $t0, $t0, $a1
    sll $t0, $t0, 19
    move $a1, $t0
    bgez $a1, 12f
     sra $t1, $a1, 6
    addiu $at, $a1, 0x3F
    sra $t1, $at, 6
12:
    move $a1, $t1
    jal TouchBallRider
     sw $t1, 0x2C($sp)
    beq $v0, $zero, 13f
     li $a2, 0x80
    lhu $t2, 0x10($s0)
    lui $at, %hi(riders+0x2D2)
    sh $t2, %lo(riders+0x2D2)($at)
13:
    lw $a0, 0x24($sp)
    lw $a1, 0x2C($sp)
    jal TouchBallRider
     li $a3, 0x1
    beq $v0, $zero, 14f
     li $a2, 0x80
    lhu $t3, 0x10($s0)
    lui $at, %hi(riders+0x8DE)
    sh $t3, %lo(riders+0x8DE)($at)
14:
    lw $a0, 0x24($sp)
    lw $a1, 0x2C($sp)
    jal TouchBallRider
     li $a3, 0x2
    beq $v0, $zero, 15f
     li $a2, 0x80
    lhu $t4, 0x10($s0)
    lui $at, %hi(riders+0xEEA)
    sh $t4, %lo(riders+0xEEA)($at)
15:
    lw $a0, 0x24($sp)
    lw $a1, 0x2C($sp)
    jal TouchBallRider
     li $a3, 0x3
    beq $v0, $zero, 16f
     nop
    lhu $t5, 0x10($s0)
    lui $at, %hi(riders+0x14F6)
    sh $t5, %lo(riders+0x14F6)($at)
16:
    lh $t6, 0x4A($s0)
    lui $a0, %hi(scene_draw_list_7)
    bgtz $t6, 17f
     addiu $a0, $a0, %lo(scene_draw_list_7)
    jal ObjectFree
     move $a0, $s0
    b 18f
     lw $ra, 0x1C($sp)
17:
    lui $a1, %hi(BombBlastDraw)
    addiu $a1, $a1, %lo(BombBlastDraw)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
18:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 800621DC BombBlastInit
# WHAT IT DOES: Sets a blast up, with its sound.
# HOW: Small and not see-through yet.
# Entry: the blast. Exit: nothing.
.section .text.BombBlastInit, "ax", @progbits
.globl BombBlastInit
BombBlastInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    lw $t8, 0x38($a0)
    lw $t9, 0x3C($a0)
    lw $t0, 0x40($a0)
    li $t6, 0x4
    li $t7, 0xFF
    move $s0, $a0
    sh $t6, 0x4C($a0)
    sh $t7, 0x4A($a0)
    sh $zero, 0x48($a0)
    sw $t8, 0x2C($a0)
    sw $t9, 0x30($a0)
    sw $t0, 0x34($a0)
    li $a0, 0x13
    addiu $a1, $s0, 0x38
    li $a2, 0x7F
    jal SoundRequestOnce
     li $a3, 0x32
    lui $a1, %hi(BombBlastUpdate)
    addiu $a1, $a1, %lo(BombBlastUpdate)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8006224C BombBlastMake
# WHAT IT DOES: Makes a blast.
# HOW: Priority 3, behind nearly everything.
# Entry: where, and what goes into hit_by of the riders it hits. Exit: nothing.
.section .text.BombBlastMake, "ax", @progbits
.globl BombBlastMake
BombBlastMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(BombBlastInit)
    addiu $a0, $a0, %lo(BombBlastInit)
    li $a2, 0x3
    jal ObjectMakeRawWithArg
     move $a1, $zero
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x18($sp)
    nop
    sw $t6, 0x38($v0)
    lw $t7, 0x1C($sp)
    nop
    sw $t7, 0x3C($v0)
    lw $t8, 0x20($sp)
    nop
    sw $t8, 0x40($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
