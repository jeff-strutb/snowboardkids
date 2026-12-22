# A flat picture that leaps out of the ground of a course again and again: it
# flies off along a fixed heading, falls, and after a while of random length
# starts over from its place.

.set noreorder
.set noat
.set nomacro

# @routine 80055C7C LeapingSpriteDraw
# WHAT IT DOES: Draws the leaping picture when it can be seen.
# HOW: Makes its matrix, the identity moved to its place, then loads the
#   32 by 32 picture and draws four corners. The flag that asks for a new
#   matrix is never cleared, so one is made at every call.
# Entry: the object. Exit: nothing.
.section .text.LeapingSpriteDraw, "ax", @progbits
.globl LeapingSpriteDraw
LeapingSpriteDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x90
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x40($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 4f
     lw $ra, 0x1C($sp)
    lb $t8, 0x40($s0)
    lui $t9, %hi(xform_identity)
    beq $t8, $zero, 2f
     addiu $t9, $t9, %lo(xform_identity)
    lw $at, 0x0($t9)
    addiu $a0, $sp, 0x70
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
    sw $t8, 0x84($sp)
    lw $t6, 0x1C($s0)
    nop
    sw $t6, 0x88($sp)
    lw $t9, 0x20($s0)
    jal MatrixMake
     sw $t9, 0x8C($sp)
    sw $v0, 0x3C($s0)
2:
    lw $t7, 0x3C($s0)
    lui $v1, %hi(gfx_next)
    beq $t7, $zero, 3f
     addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    lui $t6, %hi(flat_drawing_begin)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $ra, 0x600                       # 0x06000000
    addiu $t6, $t6, %lo(flat_drawing_begin)
    sw $t6, 0x4($v0)
    sw $ra, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0xFD50                      # 0xFD500000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    sw $t7, 0x0($v0)
    lw $t8, 0x30($s0)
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
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t8, 0x70F                       # 0x070FF400
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t8, $t8, 0xF400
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
    lw $t7, 0x34($s0)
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
    lui $t9, 0xE600                      # 0xE6000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($v1)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($v1)
    lui $t6, 0x703                       # 0x0703C000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    ori $t6, $t6, 0xC000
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
    lw $t9, 0x3C($s0)
    lui $t8, 0x100                       # 0x01000040
    sw $t9, 0x4($v0)
    lw $v0, 0x0($v1)
    ori $t8, $t8, 0x40
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($v1)
    lui $t6, %hi(billboard_mtx)
    sw $t8, 0x0($v0)
    lw $t6, %lo(billboard_mtx)($t6)
    lui $t8, %hi(leaping_sprite_corners)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t7, 0x400                       # 0x0400103F
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($v1)
    ori $t7, $t7, 0x103F
    addiu $t8, $t8, %lo(leaping_sprite_corners)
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
    lw $v0, 0x0($v1)
    lui $t6, %hi(flat_drawing_end)
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    addiu $t6, $t6, %lo(flat_drawing_end)
    sw $t6, 0x4($v0)
    sw $ra, 0x0($v0)
3:
    lw $ra, 0x1C($sp)
4:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80055FA4 LeapingSpriteFly
# WHAT IT DOES: Flies the leaping picture for as long as its timer runs.
# HOW: Turns its speed to the heading and adds it to the place, then pulls the
#   speed down. When the time is up it waits a random while in LeapingSpriteWait;
#   this last frame still moves and draws it.
# Entry: the object. Exit: nothing.
.section .text.LeapingSpriteFly, "ax", @progbits
.globl LeapingSpriteFly
LeapingSpriteFly:
    addiu $sp, $sp, -0x50
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x38($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x38($a0)
    lh $t8, 0x38($a0)
    nop
    bne $t8, $zero, 1f
     addiu $a0, $sp, 0x24
    jal RandomDraw
     nop
    addiu $t9, $v0, 0x1E
    lui $a1, %hi(LeapingSpriteWait)
    sh $t9, 0x38($s0)
    addiu $a1, $a1, %lo(LeapingSpriteWait)
    jal ObjectSetUpdate
     move $a0, $s0
    addiu $a0, $sp, 0x24
1:
    jal TurnY
     li $a1, 0x6D0
    addiu $a0, $sp, 0x24
    addiu $a1, $s0, 0x24
    jal TurnPoint
     addiu $a2, $sp, 0x44
    lw $t0, 0x18($s0)
    lw $t1, 0x44($sp)
    lw $t3, 0x1C($s0)
    addu $t2, $t0, $t1
    sw $t2, 0x18($s0)
    lw $t4, 0x48($sp)
    lw $t6, 0x20($s0)
    addu $t5, $t3, $t4
    sw $t5, 0x1C($s0)
    lw $t7, 0x4C($sp)
    lw $t9, 0x28($s0)
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(LeapingSpriteDraw)
    addu $t8, $t6, $t7
    addiu $t0, $t9, -0x4000
    sw $t8, 0x20($s0)
    sw $t0, 0x28($s0)
    addiu $a1, $a1, %lo(LeapingSpriteDraw)
    addiu $a0, $a0, %lo(scene_draw_list_5)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80056070 LeapingSpriteWait
# WHAT IT DOES: Waits, out of sight, then starts a leap.
# HOW: At the timer's end puts the picture back at its place with a speed
#   straight ahead and 90 frames to fly.
# Entry: the object. Exit: nothing.
.section .text.LeapingSpriteWait, "ax", @progbits
.globl LeapingSpriteWait
LeapingSpriteWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x38($a0)
    lui $t2, %hi(leaping_sprite_places)
    addiu $t7, $t6, -0x1
    sh $t7, 0x38($a0)
    lh $t8, 0x38($a0)
    li $t9, 0x5A
    bne $t8, $zero, 1f
     addiu $t2, $t2, %lo(leaping_sprite_places)
    lhu $t0, 0x10($a0)
    sh $t9, 0x38($a0)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addu $t3, $t1, $t2
    lw $at, 0x0($t3)
    lui $t6, 0xFFF0                      # 0xFFF00000
    sw $at, 0x18($a0)
    lw $t5, 0x4($t3)
    lui $a1, %hi(LeapingSpriteFly)
    sw $t5, 0x1C($a0)
    lw $at, 0x8($t3)
    sw $zero, 0x24($a0)
    sw $zero, 0x28($a0)
    sw $t6, 0x2C($a0)
    addiu $a1, $a1, %lo(LeapingSpriteFly)
    jal ObjectSetUpdate
     sw $at, 0x20($a0)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800560F4 LeapingSpriteInit
# WHAT IT DOES: Sets up a leaping picture.
# HOW: The first leap comes later the higher its number, so that they do not
#   leap together. Finds the picture, number arg + 3 of its sheet.
# Entry: the object. Exit: nothing.
.section .text.LeapingSpriteInit, "ax", @progbits
.globl LeapingSpriteInit
LeapingSpriteInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x10($a0)
    move $s0, $a0
    sll $t7, $t6, 4
    subu $t7, $t7, $t6
    sll $t7, $t7, 1
    addiu $t8, $t7, 0x1E
    sh $t8, 0x38($a0)
    lui $a0, %hi(loaded_blocks+0x3A)
    lh $a0, %lo(loaded_blocks+0x3A)($a0)
    jal MemoryAddress
     nop
    lhu $a1, 0x10($s0)
    move $a0, $v0
    addiu $a1, $a1, 0x3
    andi $t9, $a1, 0xFFFF
    move $a1, $t9
    addiu $a2, $s0, 0x30
    jal SpriteFind
     addiu $a3, $s0, 0x34
    lui $a1, %hi(LeapingSpriteWait)
    addiu $a1, $a1, %lo(LeapingSpriteWait)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
