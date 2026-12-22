# The twinkle on the title.

.set noreorder
.set noat
.set nomacro

# @routine 80054644 TitleTwinkleDraw
# WHAT IT DOES: Draws the picture, at rest for 32 frames and twinkling for 32.
# HOW: Twinkling, two frames to an image.
# Entry: the object. Exit: nothing.
.section .text.TitleTwinkleDraw, "ax", @progbits
.globl TitleTwinkleDraw
TitleTwinkleDraw:
    lui $t6, %hi(frame_counter)
    lh $t6, %lo(frame_counter)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x3E
    slti $at, $t7, 0x1F
    sw $ra, 0x14($sp)
    bne $at, $zero, 1f
     sw $a0, 0x18($sp)
    lui $a0, %hi(loaded_blocks+0xC)
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x18($sp)
    move $a2, $v0
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    jal SpriteDraw
     li $a3, 0x1
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(loaded_blocks+0xC)
    lh $a0, %lo(loaded_blocks+0xC)($a0)
    jal MemoryAddress
     nop
    lui $t8, %hi(frame_counter)
    lh $t8, %lo(frame_counter)($t8)
    lw $v1, 0x18($sp)
    andi $t9, $t8, 0x1E
    sra $t0, $t9, 1
    lui $a3, %hi(twinkle_images)
    addu $a3, $a3, $t0
    lbu $a3, %lo(twinkle_images)($a3)
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    jal SpriteDraw
     move $a2, $v0
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800546E4 TitleTwinkleUpdate
# WHAT IT DOES: Keeps the picture on the screen.
# HOW: Asks to be drawn each frame.
# Entry: the object. Exit: nothing.
.section .text.TitleTwinkleUpdate, "ax", @progbits
.globl TitleTwinkleUpdate
TitleTwinkleUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(TitleTwinkleDraw)
    addiu $a1, $a1, %lo(TitleTwinkleDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80054714 TitleTwinkleInit
# WHAT IT DOES: Starts it at its place.
# HOW: Looks the place up by arg.
# Entry: the object. Exit: nothing.
.section .text.TitleTwinkleInit, "ax", @progbits
.globl TitleTwinkleInit
TitleTwinkleInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t7, 0x10($a0)
    lui $t9, %hi(twinkle_places)
    addiu $t9, $t9, %lo(twinkle_places)
    sll $t8, $t7, 2
    addu $v0, $t8, $t9
    lh $t0, 0x0($v0)
    lui $a1, %hi(TitleTwinkleUpdate)
    sh $t0, 0x18($a0)
    lh $t1, 0x2($v0)
    addiu $a1, $a1, %lo(TitleTwinkleUpdate)
    jal ObjectSetUpdate
     sh $t1, 0x1A($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
