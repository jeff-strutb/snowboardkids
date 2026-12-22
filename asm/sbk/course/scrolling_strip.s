# A strip of a course whose texture runs: its display list is drawn with the
# second tile moved on a little every frame. Some make a noise.

.set noreorder
.set noat
.set nomacro

# @routine 800572A0 ScrollingStripDraw
# WHAT IT DOES: Draws the strip.
# HOW: Points segments 2 and 3 at the course's files, loads the 32 by 64
#   picture and its palette, moves the tile down by the scroll and calls the
#   strip's own list.
# Entry: the object. Exit: nothing.
.section .text.ScrollingStripDraw, "ax", @progbits
.globl ScrollingStripDraw
ScrollingStripDraw:
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    addiu $sp, $sp, -0x38
    addiu $t6, $v1, 0x8
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $t6, 0x0($a1)
    lui $t7, 0xE700                      # 0xE7000000
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t8, $v1, 0x8
    move $s0, $a0
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    jal MemoryAddress
     sw $v1, 0x24($sp)
    lw $a2, 0x24($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t7, 0xBC00                      # 0xBC000C06
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    ori $t7, $t7, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t7, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x20($sp)
    lw $t5, 0x20($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t5)
    lw $v1, 0x0($a1)
    lui $t9, 0x102                       # 0x01020040
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    lui $t6, %hi(mtx_identity)
    addiu $t6, $t6, %lo(mtx_identity)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xFD50                      # 0xFD500000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t8, 0x0($v1)
    lw $t9, 0x18($s0)
    lui $t8, 0x701                       # 0x07018050
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    ori $t8, $t8, 0x8050
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($v1)
    sw $t8, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0xE600                      # 0xE6000000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t6, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x71F                       # 0x071FF400
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t9, $t9, 0xF400
    lui $t8, 0xF300                      # 0xF3000000
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x1                         # 0x00018050
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    lui $t9, 0xF540                      # 0xF5400400
    ori $t9, $t9, 0x400
    ori $t6, $t6, 0x8050
    sw $t6, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0x7                         # 0x0007C0FC
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    ori $t9, $t9, 0xC0FC
    lui $t8, 0xF200                      # 0xF2000000
    sw $t8, 0x0($v1)
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $at, 0xF200                      # 0xF2000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    lh $t7, 0x20($s0)
    nop
    sll $t8, $t7, 2
    andi $t9, $t8, 0xFFF
    or $t6, $t9, $at
    sw $t6, 0x0($v1)
    lh $t7, 0x20($s0)
    nop
    addiu $t8, $t7, 0x40
    sll $t9, $t8, 2
    andi $t6, $t9, 0xFFF
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $t8, 0x0($v1)
    lw $t9, 0x1C($s0)
    lui $t7, 0xE800                      # 0xE8000000
    sw $t9, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xF500                      # 0xF5000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t7, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t6, 0x700                       # 0x07000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0x100
    sw $t9, 0x0($v1)
    sw $t6, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t8, 0xE600                      # 0xE6000000
    addiu $t7, $v1, 0x8
    sw $t7, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t8, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($a1)
    ori $t7, $t7, 0xC000
    lui $t6, 0xF000                      # 0xF0000000
    sw $t6, 0x0($v1)
    sw $t7, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $v1, 0x0($a1)
    lui $t7, 0x600                       # 0x06000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t7, 0x0($v1)
    lw $t8, 0x24($s0)
    nop
    sw $t8, 0x4($v1)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80057548 ScrollingStripUpdate
# WHAT IT DOES: Runs the strip's texture on and has it drawn, every frame.
# HOW: The scroll goes round in 64 lines, two a frame. A strip with a noise asks
#   for it again each frame from its place.
# Entry: the object. Exit: nothing.
.section .text.ScrollingStripUpdate, "ax", @progbits
.globl ScrollingStripUpdate
ScrollingStripUpdate:
    addiu $sp, $sp, -0x28
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $t6, 0x20($a0)
    lw $v0, 0x2C($a0)
    addiu $t7, $t6, 0x2
    sh $t7, 0x20($a0)
    lh $t8, 0x20($a0)
    move $s0, $a0
    andi $t9, $t8, 0x3F
    beq $v0, $zero, 1f
     sh $t9, 0x20($a0)
    sll $t0, $v0, 2
    mtc1 $zero, $f4
    subu $t0, $t0, $v0
    lui $t1, %hi(scrolling_strip_noise_places)
    addiu $t1, $t1, %lo(scrolling_strip_noise_places)
    sll $t0, $t0, 2
    li $t2, 0xA
    sw $t2, 0x14($sp)
    addu $a1, $t0, $t1
    li $a0, 0xE
    li $a2, 0x7F
    li $a3, 0x32
    jal SoundRequestWithPitch
     swc1 $f4, 0x10($sp)
1:
    lw $t3, 0x28($s0)
    lui $a0, %hi(scene_draw_list_1)
    beq $t3, $zero, 2f
     addiu $a0, $a0, %lo(scene_draw_list_1)
    lui $a0, %hi(scene_draw_list_7)
    lui $a1, %hi(ScrollingStripDraw)
    addiu $a1, $a1, %lo(ScrollingStripDraw)
    addiu $a0, $a0, %lo(scene_draw_list_7)
    jal DrawQueueAdd
     move $a2, $s0
    b 3f
     lw $ra, 0x24($sp)
2:
    lui $a1, %hi(ScrollingStripDraw)
    addiu $a1, $a1, %lo(ScrollingStripDraw)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x24($sp)
3:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80057600 ScrollingStripInit
# WHAT IT DOES: Sets up a strip.
# HOW: Finds its picture and takes the rest from its entry in scrolling_strips.
# Entry: the object. Exit: nothing.
.section .text.ScrollingStripInit, "ax", @progbits
.globl ScrollingStripInit
ScrollingStripInit:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    sw $ra, 0x1C($sp)
    move $s0, $a0
    sh $zero, 0x20($a0)
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lhu $t6, 0x10($s0)
    lui $a1, %hi(scrolling_strips+0x4)
    sll $t7, $t6, 3
    addu $a1, $a1, $t7
    lhu $a1, %lo(scrolling_strips+0x4)($a1)
    move $a0, $v0
    addiu $a2, $s0, 0x18
    jal SpriteFind
     addiu $a3, $s0, 0x1C
    lhu $t8, 0x10($s0)
    lui $t0, %hi(scrolling_strips)
    addiu $t0, $t0, %lo(scrolling_strips)
    sll $t9, $t8, 3
    addu $v0, $t9, $t0
    lw $t1, 0x0($v0)
    lui $a1, %hi(ScrollingStripUpdate)
    sw $t1, 0x24($s0)
    lbu $t2, 0x6($v0)
    addiu $a1, $a1, %lo(ScrollingStripUpdate)
    sw $t2, 0x28($s0)
    lbu $t3, 0x7($v0)
    move $a0, $s0
    jal ObjectSetUpdate
     sw $t3, 0x2C($s0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
