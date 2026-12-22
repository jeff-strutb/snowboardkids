# Draws every mark the boards left this frame, sorted by image so that each
# image is loaded once. snow_tracks.c makes them.

.set noreorder
.set noat
.set nomacro

# @routine 80050458 SnowTracksDraw
# WHAT IT DOES: Draws the marks of all boards into the current view.
# HOW: On the frame's first view every strip is told to make its matrix again.
#   Each image is loaded only if a strip uses it, and strips out of sight are
#   passed over.
# Entry: the drawer, with the images. Exit: nothing.
.section .text.SnowTracksDraw, "ax", @progbits
.globl SnowTracksDraw
SnowTracksDraw:
    addiu $sp, $sp, -0xC0
    lui $t6, %hi(xform_identity)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0xC0($sp)
    addiu $t6, $t6, %lo(xform_identity)
    lw $at, 0x0($t6)
    addiu $fp, $sp, 0x94
    sw $at, 0x0($fp)
    lw $t9, 0x4($t6)
    lui $t4, %hi(first_view_of_frame)
    sw $t9, 0x4($fp)
    lw $at, 0x8($t6)
    lui $s1, %hi(gfx_next)
    sw $at, 0x8($fp)
    lw $t9, 0xC($t6)
    lui $t7, %hi(flat_drawing_begin)
    sw $t9, 0xC($fp)
    lw $at, 0x10($t6)
    addiu $s1, $s1, %lo(gfx_next)
    sw $at, 0x10($fp)
    lw $t9, 0x14($t6)
    addiu $t7, $t7, %lo(flat_drawing_begin)
    sw $t9, 0x14($fp)
    lw $at, 0x18($t6)
    lui $t8, 0x600                       # 0x06000000
    sw $at, 0x18($fp)
    lw $t9, 0x1C($t6)
    lui $t6, %hi(track_lists)
    sw $t9, 0x1C($fp)
    lbu $t4, %lo(first_view_of_frame)($t4)
    addiu $t6, $t6, %lo(track_lists)
    beq $t4, $zero, 4f
     lui $s7, 0x6                         # 0x00060000
    lui $v1, %hi(track_lists)
    lui $a0, %hi(cameras)
    addiu $a0, $a0, %lo(cameras)
    addiu $v1, $v1, %lo(track_lists)
    li $v0, 0x1
1:
    lw $s0, 0x0($v1)
    addiu $v1, $v1, 0x4
    beq $s0, $zero, 3f
     nop
2:
    sb $v0, 0x10($s0)
    lw $s0, 0x0($s0)
    nop
    bne $s0, $zero, 2b
     nop
3:
    bne $v1, $a0, 1b
     nop
4:
    lw $v0, 0x0($s1)
    lui $s6, 0xB106                      # 0xB1060000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s1)
    sw $t7, 0x4($v0)
    sw $t8, 0x0($v0)
    lui $s5, 0x400                       # 0x0400103F
    lui $s4, %hi(billboard_mtx)
    lui $s3, 0x100                       # 0x01000040
    lui $s2, 0x102                       # 0x01020040
    ori $s2, $s2, 0x40
    ori $s3, $s3, 0x40
    addiu $s4, $s4, %lo(billboard_mtx)
    ori $s5, $s5, 0x103F
    sw $t6, 0x40($sp)
    sw $zero, 0x44($sp)
    ori $s6, $s6, 0x402
    ori $s7, $s7, 0x200
5:
    lw $t9, 0x40($sp)
    nop
    lw $s0, 0x0($t9)
    nop
    beq $s0, $zero, 6f
     nop
    lw $v0, 0x0($s1)
    lui $t5, 0xFD50                      # 0xFD500000
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s1)
    sw $t5, 0x0($v0)
    lw $t7, 0x44($sp)
    lw $t8, 0xC0($sp)
    lui $t5, 0x708                       # 0x07080200
    addu $t3, $t8, $t7
    lw $t6, 0x18($t3)
    ori $t5, $t5, 0x200
    sw $t6, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t4, 0xF550                      # 0xF5500000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s1)
    sw $t5, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($s1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s1)
    sw $zero, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($s1)
    lui $t4, 0x703                       # 0x0703F800
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s1)
    ori $t4, $t4, 0xF800
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s1)
    sw $zero, 0x4($v0)
    sw $t8, 0x0($v0)
    lw $v0, 0x0($s1)
    lui $t9, 0x8                         # 0x00080200
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s1)
    lui $t6, 0xF540                      # 0xF5400200
    ori $t6, $t6, 0x200
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($s1)
    lui $t8, 0x3                         # 0x0003C03C
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s1)
    ori $t8, $t8, 0xC03C
    lui $t5, 0xF200                      # 0xF2000000
    sw $t5, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t6, 0xFD10                      # 0xFD100000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s1)
    sw $t6, 0x0($v0)
    lw $t9, 0x28($t3)
    lui $t5, 0xE800                      # 0xE8000000
    sw $t9, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t7, 0xF500                      # 0xF5000100
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s1)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    lw $v0, 0x0($s1)
    ori $t7, $t7, 0x100
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s1)
    lui $t6, 0x700                       # 0x07000000
    sw $t6, 0x4($v0)
    sw $t7, 0x0($v0)
    lw $v0, 0x0($s1)
    lui $t4, 0xE600                      # 0xE6000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s1)
    sw $zero, 0x4($v0)
    sw $t4, 0x0($v0)
    lw $v0, 0x0($s1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s1)
    ori $t7, $t7, 0xC000
    lui $t8, 0xF000                      # 0xF0000000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($s1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
6:
    beq $s0, $zero, 10f
     lw $t8, 0x44($sp)
7:
    lw $a0, 0x4($s0)
    jal ViewDrawsPoint
     nop
    beq $v0, $zero, 9f
     nop
    lbu $t4, 0x10($s0)
    nop
    beq $t4, $zero, 8f
     nop
    lw $t5, 0x4($s0)
    sb $zero, 0x10($s0)
    lw $t8, 0x0($t5)
    move $a0, $fp
    sw $t8, 0xA8($sp)
    lw $t7, 0x4($s0)
    nop
    lw $t6, 0x4($t7)
    nop
    sw $t6, 0xAC($sp)
    lw $t9, 0x4($s0)
    nop
    lw $t4, 0x8($t9)
    jal MatrixMake
     sw $t4, 0xB0($sp)
    sw $v0, 0xC($s0)
8:
    lw $v0, 0x0($s1)
    nop
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s1)
    sw $s2, 0x0($v0)
    lw $t8, 0xC($s0)
    nop
    sw $t8, 0x4($v0)
    lw $v0, 0x0($s1)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s1)
    sw $s3, 0x0($v0)
    lw $t6, 0x0($s4)
    nop
    sw $t6, 0x4($v0)
    lw $v0, 0x0($s1)
    nop
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s1)
    sw $s5, 0x0($v0)
    lw $t4, 0x8($s0)
    nop
    sw $t4, 0x4($v0)
    lw $v0, 0x0($s1)
    nop
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s1)
    sw $s7, 0x4($v0)
    sw $s6, 0x0($v0)
9:
    lw $s0, 0x0($s0)
    nop
    bne $s0, $zero, 7b
     nop
    lw $t8, 0x44($sp)
10:
    lw $t6, 0x40($sp)
    lui $t4, %hi(cameras)
    addiu $t4, $t4, %lo(cameras)
    addiu $t7, $t8, 0x4
    addiu $t9, $t6, 0x4
    sw $t9, 0x40($sp)
    bne $t9, $t4, 5b
     sw $t7, 0x44($sp)
    lw $v0, 0x0($s1)
    lui $t7, %hi(flat_drawing_end)
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s1)
    addiu $t7, $t7, %lo(flat_drawing_end)
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $ra, 0x3C($sp)
    lw $fp, 0x38($sp)
    lw $s7, 0x34($sp)
    lw $s6, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0xC0

# @routine 80050888 SnowTracksUpdate
# WHAT IT DOES: Runs the drawer: empties the lists before the tracks fill them
#   again and asks to be drawn.
# HOW: It has a higher priority than the tracks, so it runs before them.
# Entry: the drawer. Exit: nothing.
.section .text.SnowTracksUpdate, "ax", @progbits
.globl SnowTracksUpdate
SnowTracksUpdate:
    lui $at, %hi(track_lists+0x4)
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $zero, %lo(track_lists)($at)
    sw $zero, %lo(track_lists+0x4)($at)
    sw $ra, 0x14($sp)
    lui $at, %hi(track_lists+0xC)
    lui $a0, %hi(scene_draw_list_6)
    lui $a1, %hi(SnowTracksDraw)
    sw $zero, %lo(track_lists+0x8)($at)
    sw $zero, %lo(track_lists+0xC)($at)
    addiu $a1, $a1, %lo(SnowTracksDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_6)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800508D0 SnowTracksInit
# WHAT IT DOES: Starts the drawer.
# HOW: Looks up the four images in the effects file, then runs its first frame.
# Entry: the drawer. Exit: nothing.
.section .text.SnowTracksInit, "ax", @progbits
.globl SnowTracksInit
SnowTracksInit:
    addiu $sp, $sp, -0x38
    sw $s4, 0x28($sp)
    sw $s0, 0x18($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lui $s0, %hi(ground_images)
    lui $s4, %hi(loaded_blocks)
    move $s6, $a0
    sw $ra, 0x34($sp)
    addiu $s4, $s4, %lo(loaded_blocks)
    addiu $s0, $s0, %lo(ground_images)
    move $s1, $zero
    addiu $s2, $a0, 0x18
    addiu $s3, $a0, 0x28
    li $s5, 0x10
1:
    lh $a0, 0x38($s4)
    jal MemoryAddress
     nop
    lhu $a1, 0x0($s0)
    move $a0, $v0
    move $a2, $s2
    jal SpriteFind
     move $a3, $s3
    addiu $s1, $s1, 0x4
    addiu $s0, $s0, 0x2
    addiu $s2, $s2, 0x4
    bne $s1, $s5, 1b
     addiu $s3, $s3, 0x4
    jal SnowTracksUpdate
     move $a0, $s6
    lui $a1, %hi(SnowTracksUpdate)
    addiu $a1, $a1, %lo(SnowTracksUpdate)
    jal ObjectSetUpdate
     move $a0, $s6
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
