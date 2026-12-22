# The flat pictures that stand at fixed places of a course and stop riders.

.set noreorder
.set noat
.set nomacro

# @routine 8006A894 StandingSpritesDraw
# WHAT IT DOES: Draws the standing pictures that can be seen.
# HOW: The kind is the number in the sprite bank. Picture and palette are
#   loaded only when they differ from the last one's, in the size the bank
#   gives; each kind has its own four corners.
# Entry: the object. Exit: nothing.
.section .text.StandingSpritesDraw, "ax", @progbits
.globl StandingSpritesDraw
StandingSpritesDraw:
    addiu $sp, $sp, -0xC8
    sw $s0, 0x20($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    sw $fp, 0x40($sp)
    sw $s2, 0x28($sp)
    addiu $t7, $v0, 0x8
    sw $ra, 0x44($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    sw $t7, 0x0($s0)
    lui $t9, %hi(flat_drawing_begin)
    li $fp, -0x1
    addiu $t9, $t9, %lo(flat_drawing_begin)
    lui $t8, 0x600                       # 0x06000000
    sll $s2, $fp, 16
    lui $t5, %hi(course)
    sw $t8, 0x0($v0)
    sw $t9, 0x4($v0)
    lh $t5, %lo(course)($t5)
    sra $t6, $s2, 16
    move $s2, $t6
    lui $s1, %hi(standing_sprite_lists)
    sll $t6, $t5, 2
    addu $s1, $s1, $t6
    lw $s1, %lo(standing_sprite_lists)($s1)
    move $s7, $a0
    lb $t7, 0x0($s1)
    move $s3, $zero
    beq $fp, $t7, 12f
     lui $s6, 0xE700                      # 0xE7000000
    lui $s5, 0x700                       # 0x07000000
    lui $s4, 0xE600                      # 0xE6000000
1:
    jal ViewDrawsPoint
     addiu $a0, $s1, 0x4
    beq $v0, $zero, 11f
     nop
    lb $v0, 0x0($s1)
    lui $a0, %hi(loaded_blocks+0x38)
    beq $s2, $v0, 10f
     nop
    sll $s2, $v0, 16
    sra $t8, $s2, 16
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     move $s2, $t8
    addiu $t9, $sp, 0xB6
    addiu $t5, $sp, 0xB4
    sw $t5, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a0, $v0
    andi $a1, $s2, 0xFFFF
    addiu $a2, $sp, 0xBC
    jal SpriteFindSized
     addiu $a3, $sp, 0xB8
    lw $v1, 0x0($s0)
    lui $t7, 0xFD50                      # 0xFD500000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($s0)
    sw $t7, 0x0($v1)
    lw $t8, 0xBC($sp)
    lui $t6, 0x708                       # 0x07080200
    sw $t8, 0x4($v1)
    lw $a0, 0x0($s0)
    ori $t6, $t6, 0x200
    addiu $t9, $a0, 0x8
    sw $t9, 0x0($s0)
    lui $t5, 0xF550                      # 0xF5500000
    sw $t5, 0x0($a0)
    sw $t6, 0x4($a0)
    lw $a1, 0x0($s0)
    lui $t9, 0xF300                      # 0xF3000000
    addiu $t7, $a1, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($a1)
    sw $s4, 0x0($a1)
    lw $t4, 0x0($s0)
    li $t2, 0x7FF
    addiu $t8, $t4, 0x8
    sw $t8, 0x0($s0)
    sw $t9, 0x0($t4)
    lh $t5, 0xB6($sp)
    lh $t6, 0xB4($sp)
    lh $v0, 0xB6($sp)
    multu $t5, $t6
    mflo $a2
    addiu $a2, $a2, 0x3
    sra $t7, $a2, 2
    addiu $a2, $t7, -0x1
    slti $at, $a2, 0x7FF
    beq $at, $zero, 2f
     nop
    b 2f
     move $t2, $a2
2:
    bgez $v0, 3f
     sra $t8, $v0, 4
    addiu $at, $v0, 0xF
    sra $t8, $at, 4
3:
    bgtz $t8, 4f
     move $v0, $t8
    b 5f
     li $t3, 0x1
4:
    move $t3, $v0
5:
    bgtz $v0, 6f
     addiu $t9, $t3, 0x7FF
    b 7f
     li $t1, 0x1
6:
    move $t1, $v0
7:
    div $zero, $t9, $t1
    bne $t1, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $t1, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 9f
     nop
    break 6
9:
    andi $t8, $t2, 0xFFF
    sll $t9, $t8, 12
    lui $at, 0xF540                      # 0xF5400000
    mflo $t5
    andi $t6, $t5, 0xFFF
    or $t7, $t6, $s5
    or $t5, $t7, $t9
    sw $t5, 0x4($t4)
    lw $v0, 0x0($s0)
    nop
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    lh $t7, 0xB6($sp)
    lw $v0, 0x0($s0)
    sra $t9, $t7, 1
    addiu $t5, $t9, 0x7
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sra $t6, $t5, 3
    andi $t8, $t6, 0x1FF
    sll $t7, $t8, 9
    lui $t5, 0x8                         # 0x00080200
    ori $t5, $t5, 0x200
    or $t9, $t7, $at
    sw $t9, 0x0($v0)
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t8, 0xF200                      # 0xF2000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $t8, 0x0($v0)
    lh $t7, 0xB6($sp)
    nop
    addiu $t9, $t7, -0x1
    lh $t7, 0xB4($sp)
    sll $t5, $t9, 2
    andi $t6, $t5, 0xFFF
    addiu $t9, $t7, -0x1
    sll $t5, $t9, 2
    sll $t8, $t6, 12
    andi $t6, $t5, 0xFFF
    or $t7, $t8, $t6
    sw $t7, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    sw $t5, 0x0($v0)
    lw $t8, 0xB8($sp)
    move $a2, $v0
    sw $t8, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t7, 0xE800                      # 0xE8000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    move $a3, $v0
    lw $v0, 0x0($s0)
    lui $t5, 0xF500                      # 0xF5000100
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    ori $t5, $t5, 0x100
    sw $t5, 0x0($v0)
    sw $s5, 0x4($v0)
    move $t0, $v0
    lw $v0, 0x0($s0)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s4, 0x0($v0)
    move $v1, $v0
    lw $v0, 0x0($s0)
    ori $t9, $t9, 0xC000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    lui $t7, 0xF000                      # 0xF0000000
    sw $t7, 0x0($v0)
    sw $t9, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($s0)
    nop
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    move $a1, $v0
10:
    lw $v0, 0x0($s0)
    lui $t6, 0x102                       # 0x01020040
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    ori $t6, $t6, 0x40
    sw $t6, 0x0($v0)
    lw $t7, 0x18($s7)
    sll $t9, $s3, 6
    addu $t5, $t7, $t9
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0x100                       # 0x01000040
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    ori $t6, $t6, 0x40
    lui $t7, %hi(billboard_mtx)
    sw $t6, 0x0($v0)
    lw $t7, %lo(billboard_mtx)($t7)
    lui $t5, 0x400                       # 0x0400103F
    sw $t7, 0x4($v0)
    lw $v0, 0x0($s0)
    ori $t5, $t5, 0x103F
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    sw $t5, 0x0($v0)
    lb $t6, 0x0($s1)
    lui $t9, %hi(standing_sprite_corners)
    addiu $t9, $t9, %lo(standing_sprite_corners)
    sll $t7, $t6, 6
    addu $t5, $t7, $t9
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t7, 0x6                         # 0x00060200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    lui $t6, 0xB106                      # 0xB1060402
    ori $t6, $t6, 0x402
    ori $t7, $t7, 0x200
    sw $t7, 0x4($v0)
    sw $t6, 0x0($v0)
11:
    lb $t9, 0x10($s1)
    addiu $s1, $s1, 0x10
    bne $fp, $t9, 1b
     addiu $s3, $s3, 0x1
12:
    lw $v0, 0x0($s0)
    lui $t6, %hi(flat_drawing_end)
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    addiu $t6, $t6, %lo(flat_drawing_end)
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0xC8

# @routine 8006ACE8 StandingSpritesUpdate
# WHAT IT DOES: Lets the standing pictures act on the riders.
# HOW: Kinds 0 and 1 are broad and block, kind 2 is a thin post. The rest
#   is only looked at. All are tried, near a view or not.
# Entry: the object. Exit: nothing.
.section .text.StandingSpritesUpdate, "ax", @progbits
.globl StandingSpritesUpdate
StandingSpritesUpdate:
    addiu $sp, $sp, -0x48
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s0, 0x20($sp)
    lui $s0, %hi(standing_sprite_lists)
    sll $t7, $t6, 2
    addu $s0, $s0, $t7
    lw $s0, %lo(standing_sprite_lists)($s0)
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $a0, 0x48($sp)
    lb $v1, 0x0($s0)
    li $s1, -0x1
    beq $s1, $v1, 6f
     lui $s7, 0xC                         # 0x000C0000
    lui $fp, 0x60                        # 0x00600000
    lui $s6, 0x3                         # 0x00030000
    lui $s5, 0x4                         # 0x00040000
    lui $s4, 0x2                         # 0x00020000
    li $s3, 0x2
    li $s2, 0x1
1:
    beq $v1, $zero, 2f
     addiu $a0, $s0, 0x4
    beq $v1, $s2, 3f
     move $a1, $s7
    beq $v1, $s3, 4f
     addiu $a0, $s0, 0x4
    b 5f
     lb $v1, 0x10($s0)
2:
    move $a1, $s7
3:
    move $a2, $fp
    jal TouchPushRiders
     li $a3, 0x2
    b 5f
     lb $v1, 0x10($s0)
4:
    li $t8, 0x4
    sw $t8, 0x10($sp)
    move $a1, $s4
    move $a2, $s5
    jal TouchPushSlowRiders
     move $a3, $s6
    lb $v1, 0x10($s0)
5:
    addiu $s0, $s0, 0x10
    bne $s1, $v1, 1b
     nop
6:
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(StandingSpritesDraw)
    lw $a2, 0x48($sp)
    addiu $a1, $a1, %lo(StandingSpritesDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_5)
    lw $ra, 0x44($sp)
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8006AE00 StandingSpritesInit
# WHAT IT DOES: Sets up the standing pictures of the course.
# HOW: Counts the list, takes memory for one matrix each and makes them, the
#   identity moved to the place.
# Entry: the object. Exit: nothing.
.section .text.StandingSpritesInit, "ax", @progbits
.globl StandingSpritesInit
StandingSpritesInit:
    addiu $sp, $sp, -0x48
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v1, %hi(standing_sprite_lists)
    sll $t7, $t6, 2
    addu $v1, $v1, $t7
    lw $v1, %lo(standing_sprite_lists)($v1)
    sw $ra, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lb $t8, 0x0($v1)
    li $v0, -0x1
    move $s5, $a0
    move $s3, $zero
    beq $v0, $t8, 2f
     move $s0, $v1
1:
    lb $t9, 0x10($s0)
    addiu $s3, $s3, 0x1
    bne $v0, $t9, 1b
     addiu $s0, $s0, 0x10
2:
    beq $s3, $zero, 6f
     move $s0, $v1
    sll $a0, $s3, 6
    jal MemoryTake
     sw $a0, 0x30($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x42($v1)
    lh $a0, 0x42($v1)
    jal MemoryAddress
     nop
    sw $v0, 0x18($s5)
    blez $s3, 5f
     move $s1, $zero
    lui $s4, %hi(mtx_identity)
    addiu $s4, $s4, %lo(mtx_identity)
    move $s2, $zero
3:
    lw $t0, 0x18($s5)
    move $t4, $s4
    addiu $t3, $s4, 0x3C
    addu $t1, $t0, $s2
4:
    lw $at, 0x0($t4)
    addiu $t4, $t4, 0xC
    sw $at, 0x0($t1)
    lw $at, -0x8($t4)
    addiu $t1, $t1, 0xC
    sw $at, -0x8($t1)
    lw $at, -0x4($t4)
    bne $t4, $t3, 4b
     sw $at, -0x4($t1)
    lw $at, 0x0($t4)
    sll $t6, $s1, 6
    sw $at, 0x0($t1)
    lw $t5, 0x18($s5)
    addiu $a1, $s0, 0x4
    jal MatrixSetPlace
     addu $a0, $t5, $t6
    addiu $s1, $s1, 0x1
    addiu $s2, $s2, 0x40
    bne $s1, $s3, 3b
     addiu $s0, $s0, 0x10
5:
    lw $a0, 0x18($s5)
    lw $a1, 0x30($sp)
    jal osWritebackDCache
     nop
6:
    lui $a1, %hi(StandingSpritesUpdate)
    addiu $a1, $a1, %lo(StandingSpritesUpdate)
    jal ObjectSetUpdate
     move $a0, $s5
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48
