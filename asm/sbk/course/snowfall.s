# Falling snow: a box of flakes that repeats itself, so that every view is in
# the middle of it.

.set noreorder
.set noat
.set nomacro

# @routine 80063A9C SnowfallDraw
# WHAT IT DOES: Draws the snow round one view.
# HOW: One picture for all. Each flake is taken round the box to where it comes
#   nearest the eye, and drawn as a triangle turned to it.
# Entry: the snow. Exit: nothing.
.section .text.SnowfallDraw, "ax", @progbits
.globl SnowfallDraw
SnowfallDraw:
    addiu $sp, $sp, -0xD0
    sw $s0, 0x18($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v1, 0x0($s0)
    sw $ra, 0x3C($sp)
    addiu $t6, $v1, 0x8
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $t6, 0x0($s0)
    lui $t7, 0xFD50                      # 0xFD500000
    sw $t7, 0x0($v1)
    lw $t8, 0x20($a0)
    lui $t7, 0x708                       # 0x07080200
    sw $t8, 0x4($v1)
    lw $v1, 0x0($s0)
    ori $t7, $t7, 0x200
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    lui $t6, 0xF550                      # 0xF5500000
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $s1, 0xE600                      # 0xE6000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $s1, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0x70F                       # 0x070FF400
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    ori $t7, $t7, 0xF400
    lui $t6, 0xF300                      # 0xF3000000
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $s2, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $s2, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0x8                         # 0x00080200
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    lui $t6, 0xF540                      # 0xF5400400
    ori $t6, $t6, 0x400
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t6, 0x7                         # 0x0007C07C
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    ori $t6, $t6, 0xC07C
    lui $t9, 0xF200                      # 0xF2000000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $t8, 0x0($v1)
    lw $t9, 0x1C($a0)
    lui $t7, 0xE800                      # 0xE8000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0xF500                      # 0xF5000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t6, 0x700                       # 0x07000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    ori $t9, $t9, 0x100
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $s1, 0x0($v1)
    lw $v1, 0x0($s0)
    ori $t6, $t6, 0xC000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    lui $t9, 0xF000                      # 0xF0000000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t6, %hi(cutout_setup_dl)
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v1)
    sw $s2, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t9, 0x600                       # 0x06000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    addiu $t6, $t6, %lo(cutout_setup_dl)
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lui $t8, %hi(xform_identity)
    addiu $t8, $t8, %lo(xform_identity)
    lw $at, 0x0($t8)
    lw $t6, 0x4($t8)
    addiu $t7, $sp, 0xA0
    sw $at, 0x0($t7)
    sw $t6, 0x4($t7)
    lw $t6, 0xC($t8)
    lw $at, 0x8($t8)
    sw $t6, 0xC($t7)
    sw $at, 0x8($t7)
    lw $at, 0x10($t8)
    lw $t6, 0x14($t8)
    sw $at, 0x10($t7)
    sw $t6, 0x14($t7)
    lw $t6, 0x1C($t8)
    lw $at, 0x18($t8)
    lui $t9, %hi(view_number)
    sw $t6, 0x1C($t7)
    sw $at, 0x18($t7)
    lbu $t9, %lo(view_number)($t9)
    lui $t8, %hi(cameras)
    sll $t7, $t9, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 2
    subu $t7, $t7, $t9
    move $s4, $a0
    move $t0, $a0
    sll $t7, $t7, 4
    addiu $t8, $t8, %lo(cameras)
    addu $a0, $t7, $t8
    lw $v0, 0x44($a0)
    lw $t2, 0x48($a0)
    lw $t3, 0x4C($a0)
    lh $t6, 0x24($s4)
    move $s5, $zero
    subu $v0, $zero, $v0
    subu $t2, $zero, $t2
    blez $t6, 3f
     subu $t3, $zero, $t3
    lui $at, 0xFF                        # 0x00FFFFFF
    ori $s2, $at, 0xFFFF
    and $s6, $v0, $s2
    and $s7, $t2, $s2
    and $fp, $t3, $s2
    move $s1, $zero
    sw $v0, 0xC8($sp)
    sw $t2, 0xC4($sp)
    sw $t3, 0xC0($sp)
    lui $s3, 0xFF80                      # 0xFF800000
1:
    lw $t9, 0x18($s4)
    lw $v0, 0xC8($sp)
    addu $t7, $t9, $s1
    lw $t8, 0x0($t7)
    addiu $a0, $sp, 0xA0
    subu $t6, $t8, $s6
    and $t9, $t6, $s2
    addu $t7, $t9, $v0
    addu $t8, $t7, $s3
    sw $t8, 0xB4($sp)
    lw $t6, 0x18($s4)
    nop
    addu $t9, $t6, $s1
    lw $t7, 0x4($t9)
    lw $t9, 0xC4($sp)
    subu $t8, $t7, $s7
    and $t6, $t8, $s2
    addu $t7, $t6, $t9
    addu $t8, $t7, $s3
    sw $t8, 0xB8($sp)
    lw $t6, 0x18($s4)
    nop
    addu $t9, $t6, $s1
    lw $t7, 0x8($t9)
    lw $t9, 0xC0($sp)
    subu $t8, $t7, $fp
    and $t6, $t8, $s2
    addu $t7, $t6, $t9
    addu $t8, $t7, $s3
    sw $t8, 0xBC($sp)
    jal MatrixMake
     sw $t0, 0xCC($sp)
    lw $t0, 0xCC($sp)
    beq $v0, $zero, 2f
     lui $t9, 0x102                       # 0x01020040
    lw $v1, 0x0($s0)
    ori $t9, $t9, 0x40
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $v0, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($s0)
    lui $t8, 0x100                       # 0x01000040
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($s0)
    ori $t8, $t8, 0x40
    lui $t6, %hi(billboard_mtx)
    sw $t8, 0x0($v1)
    lw $t6, %lo(billboard_mtx)($t6)
    lui $t8, %hi(snowflake_corners)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($s0)
    lui $t7, 0x400                       # 0x04000C2F
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    ori $t7, $t7, 0xC2F
    addiu $t8, $t8, %lo(snowflake_corners)
    sw $t8, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($s0)
    li $t7, 0x402
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    lui $t9, 0xBF00                      # 0xBF000000
    sw $t9, 0x0($v1)
    sw $t7, 0x4($v1)
2:
    lh $t8, 0x24($t0)
    addiu $s5, $s5, 0x1
    slt $at, $s5, $t8
    bne $at, $zero, 1b
     addiu $s1, $s1, 0xC
3:
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0xD0

# @routine 80063E70 SnowfallUpdate
# WHAT IT DOES: Lets the snow fall and drift, in a pause too.
# HOW: Ten units aside and three down each frame. A flake that leaves the box at
#   the side comes in again on the other at a random place; below, it comes
#   round at the top.
# Entry: the snow. Exit: nothing.
.section .text.SnowfallUpdate, "ax", @progbits
.globl SnowfallUpdate
SnowfallUpdate:
    addiu $sp, $sp, -0x38
    sw $ra, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x24($a0)
    move $s0, $a0
    blez $t6, 3f
     move $s2, $zero
    lui $s6, 0xFF                        # 0x00FFFFFF
    ori $s6, $s6, 0xFFFF
    move $s1, $zero
    lui $s5, 0xFFFD                      # 0xFFFD0000
    lui $s4, 0x100                       # 0x01000000
    lui $s3, 0xA                         # 0x000A0000
1:
    lw $t7, 0x18($s0)
    nop
    addu $v1, $t7, $s1
    lw $t8, 0x0($v1)
    nop
    addu $t9, $t8, $s3
    sw $t9, 0x0($v1)
    lw $t0, 0x18($s0)
    nop
    addu $v1, $t0, $s1
    lw $t1, 0x0($v1)
    nop
    slt $at, $t1, $s4
    bne $at, $zero, 2f
     nop
    jal RandomDraw
     nop
    lw $t3, 0x18($s0)
    sll $t2, $v0, 16
    addu $t4, $t3, $s1
    jal RandomDraw
     sw $t2, 0x8($t4)
    lw $t6, 0x18($s0)
    sll $t5, $v0, 16
    addu $t7, $t6, $s1
    sw $t5, 0x4($t7)
    lw $t8, 0x18($s0)
    nop
    addu $t9, $t8, $s1
    sw $zero, 0x0($t9)
    lw $t0, 0x18($s0)
    nop
    addu $v1, $t0, $s1
2:
    lw $t1, 0x4($v1)
    addiu $s2, $s2, 0x1
    addu $t3, $t1, $s5
    sw $t3, 0x4($v1)
    lw $t2, 0x18($s0)
    nop
    addu $v1, $t2, $s1
    lw $t4, 0x4($v1)
    addiu $s1, $s1, 0xC
    and $t6, $t4, $s6
    sw $t6, 0x4($v1)
    lh $t5, 0x24($s0)
    nop
    slt $at, $s2, $t5
    bne $at, $zero, 1b
     nop
3:
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(SnowfallDraw)
    addiu $a1, $a1, %lo(SnowfallDraw)
    addiu $a0, $a0, %lo(scene_draw_list_5)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x34($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80063FC0 SnowfallInit
# WHAT IT DOES: Makes it snow.
# HOW: 60 flakes with one view, 15 when the screen is split; strews them over
#   the box in memory of their own.
# Entry: the snow. Exit: nothing.
.section .text.SnowfallInit, "ax", @progbits
.globl SnowfallInit
SnowfallInit:
    addiu $sp, $sp, -0x28
    lui $t6, %hi(player_count)
    lbu $t6, %lo(player_count)($t6)
    sw $s2, 0x20($sp)
    move $s2, $a0
    sw $ra, 0x24($sp)
    sw $s1, 0x1C($sp)
    beq $t6, $zero, 1f
     sw $s0, 0x18($sp)
    li $t7, 0xF
    b 2f
     sh $t7, 0x24($a0)
1:
    li $t8, 0x3C
    sh $t8, 0x24($s2)
2:
    lui $s0, %hi(loaded_blocks)
    addiu $s0, $s0, %lo(loaded_blocks)
    lh $a0, 0x38($s0)
    jal MemoryAddress
     nop
    move $a0, $v0
    li $a1, 0x42
    addiu $a2, $s2, 0x20
    jal SpriteFind
     addiu $a3, $s2, 0x1C
    lh $a0, 0x24($s2)
    nop
    sll $t9, $a0, 2
    subu $t9, $t9, $a0
    jal MemoryTake
     sll $a0, $t9, 2
    sh $v0, 0x4A($s0)
    lh $a0, 0x4A($s0)
    jal MemoryAddress
     nop
    lh $t0, 0x24($s2)
    sw $v0, 0x18($s2)
    blez $t0, 4f
     move $s1, $zero
    move $s0, $zero
3:
    jal RandomDraw
     nop
    lw $t2, 0x18($s2)
    sll $t1, $v0, 16
    addu $t3, $t2, $s0
    jal RandomDraw
     sw $t1, 0x0($t3)
    lw $t5, 0x18($s2)
    sll $t4, $v0, 16
    addu $t6, $t5, $s0
    jal RandomDraw
     sw $t4, 0x4($t6)
    lw $t8, 0x18($s2)
    sll $t7, $v0, 16
    addu $t9, $t8, $s0
    sw $t7, 0x8($t9)
    lh $t0, 0x24($s2)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t0
    bne $at, $zero, 3b
     addiu $s0, $s0, 0xC
4:
    lui $a1, %hi(SnowfallUpdate)
    addiu $a1, $a1, %lo(SnowfallUpdate)
    jal ObjectSetUpdate
     move $a0, $s2
    lw $ra, 0x24($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28
