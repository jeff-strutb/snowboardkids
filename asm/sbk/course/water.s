# Surfaces with a picture that flows over them, such as water.

.set noreorder
.set noat
.set nomacro

# @routine 8006C7F4 WaterDraw
# WHAT IT DOES: Draws the surface with its picture moved on.
# HOW: Once a frame the corners are copied out of the course's file and the
#   scroll is added to their place in the picture, 32 by 64, which repeats.
#   Without memory for the copy nothing is drawn.
# Entry: the object. Exit: nothing.
.section .text.WaterDraw, "ax", @progbits
.globl WaterDraw
WaterDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x30
    sw $ra, 0x14($sp)
    beq $t6, $zero, 2f
     move $a2, $a0
    lh $a0, 0x2C($a0)
    sw $a2, 0x30($sp)
    sll $t7, $a0, 4
    jal MatrixHeapAlloc
     move $a0, $t7
    lw $a2, 0x30($sp)
    beq $v0, $zero, 2f
     sw $v0, 0x24($a2)
    lh $t8, 0x2C($a2)
    move $a0, $zero
    blez $t8, 2f
     move $v1, $zero
1:
    lw $t7, 0x28($a2)
    lw $t9, 0x24($a2)
    addu $t8, $t7, $v1
    lw $at, 0x0($t8)
    addu $t6, $t9, $v1
    sw $at, 0x0($t6)
    lw $t7, 0x4($t8)
    addiu $a0, $a0, 0x1
    sw $t7, 0x4($t6)
    lw $at, 0x8($t8)
    nop
    sw $at, 0x8($t6)
    lw $t7, 0xC($t8)
    nop
    sw $t7, 0xC($t6)
    lw $t9, 0x24($a2)
    lh $t8, 0x20($a2)
    addu $v0, $t9, $v1
    lh $t6, 0xA($v0)
    nop
    addu $t7, $t6, $t8
    sh $t7, 0xA($v0)
    lw $t9, 0x24($a2)
    nop
    addu $v0, $t9, $v1
    lh $t8, 0xA($v0)
    addiu $v1, $v1, 0x10
    sh $t8, 0xA($v0)
    lh $t7, 0x2C($a2)
    nop
    slt $at, $a0, $t7
    bne $at, $zero, 1b
     nop
2:
    lw $t9, 0x24($a2)
    lui $a1, %hi(gfx_next)
    beq $t9, $zero, 3f
     addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t8, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t8, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t9, $t9, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    sw $a2, 0x30($sp)
    jal MemoryAddress
     sw $v1, 0x1C($sp)
    lw $ra, 0x1C($sp)
    lw $a2, 0x30($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($ra)
    lw $v1, 0x0($a1)
    lui $t8, 0x102                       # 0x01020040
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lui $t7, %hi(mtx_identity)
    addiu $t7, $t7, %lo(mtx_identity)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x600                       # 0x06000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $t6, 0x0($v1)
    lw $t8, 0x30($a2)
    lui $t9, 0xFD50                      # 0xFD500000
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $at, 0x400                       # 0x04000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t9, 0x0($v1)
    lw $t6, 0x18($a2)
    lui $t9, 0x701                       # 0x07018050
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    ori $t9, $t9, 0x8050
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x71F                       # 0x071FF400
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t6, $t6, 0xF400
    lui $t9, 0xF300                      # 0xF3000000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0x1                         # 0x00018050
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    lui $t6, 0xF540                      # 0xF5400400
    ori $t6, $t6, 0x400
    ori $t8, $t8, 0x8050
    sw $t8, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x7                         # 0x0007C0FC
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t6, $t6, 0xC0FC
    lui $t9, 0xF200                      # 0xF2000000
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $t7, 0x0($v1)
    lw $t9, 0x1C($a2)
    lui $t8, 0xE800                      # 0xE8000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xF500                      # 0xF5000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t9, $t9, 0x100
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xE600                      # 0xE6000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0x703                       # 0x0703C000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t8, $t8, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lh $t5, 0x2C($a2)
    nop
    sll $t7, $t5, 4
    addiu $t9, $t7, -0x1
    sll $t8, $t5, 10
    or $t6, $t8, $t9
    andi $t7, $t6, 0xFFFF
    or $t8, $t7, $at
    sw $t8, 0x0($v1)
    lw $t9, 0x24($a2)
    lui $t7, 0x600                       # 0x06000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    nop
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t7, 0x0($v1)
    lw $t8, 0x34($a2)
    nop
    sw $t8, 0x4($v1)
3:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x30
    jr $ra
     nop

# @routine 8006CB50 WaterUpdate
# WHAT IT DOES: Lets the picture flow on, even while the race is paused.
# HOW: The scroll goes back by two dots and starts over at one height.
# Entry: the object. Exit: nothing.
.section .text.WaterUpdate, "ax", @progbits
.globl WaterUpdate
WaterUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x20($a0)
    lw $t0, 0x38($a0)
    addiu $t7, $t6, -0x40
    sh $t7, 0x20($a0)
    lh $t8, 0x20($a0)
    move $a2, $a0
    andi $t9, $t8, 0x7FF
    beq $t0, $zero, 1f
     sh $t9, 0x20($a0)
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(WaterDraw)
    addiu $a1, $a1, %lo(WaterDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_7)
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(scene_draw_list_1)
    lui $a1, %hi(WaterDraw)
    addiu $a1, $a1, %lo(WaterDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_1)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006CBBC WaterInit
# WHAT IT DOES: Sets up a flowing surface.
# HOW: Copies its entry of the table; the count is written twice.
# Entry: the object; its arg is the number of the surface. Exit: nothing.
.section .text.WaterInit, "ax", @progbits
.globl WaterInit
WaterInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    lui $a0, %hi(loaded_blocks+0x38)
    sw $ra, 0x1C($sp)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lhu $t6, 0x10($s0)
    lui $a1, %hi(water_surfaces+0x10)
    sll $t7, $t6, 2
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    addu $a1, $a1, $t7
    lhu $a1, %lo(water_surfaces+0x10)($a1)
    move $a0, $v0
    addiu $a2, $s0, 0x18
    jal SpriteFind
     addiu $a3, $s0, 0x1C
    lui $a0, %hi(loaded_blocks+0x10)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     nop
    lhu $t8, 0x10($s0)
    lui $a1, %hi(water_surfaces+0x8)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $a1, $a1, $t9
    lw $a1, %lo(water_surfaces+0x8)($a1)
    jal SegmentAddress
     move $a0, $v0
    lhu $t0, 0x10($s0)
    lui $t2, %hi(water_surfaces)
    sll $t1, $t0, 2
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    addiu $t2, $t2, %lo(water_surfaces)
    sw $v0, 0x28($s0)
    addu $v1, $t1, $t2
    lh $t3, 0xC($v1)
    lui $a1, %hi(WaterUpdate)
    sh $t3, 0x2C($s0)
    lw $t4, 0x0($v1)
    addiu $a1, $a1, %lo(WaterUpdate)
    sw $t4, 0x30($s0)
    lw $t5, 0x4($v1)
    move $a0, $s0
    sw $t5, 0x34($s0)
    lh $t6, 0xC($v1)
    nop
    sh $t6, 0x2C($s0)
    lh $t7, 0xE($v1)
    nop
    andi $t8, $t7, 0x1
    sw $t8, 0x38($s0)
    lh $t9, 0xE($v1)
    nop
    andi $t0, $t9, 0x2
    jal ObjectSetUpdate
     sw $t0, 0x3C($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
