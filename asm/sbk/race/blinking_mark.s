# A picture that blinks on the screen as long as its object lives.

.set noreorder
.set noat
.set nomacro

# @routine 80057E10 BlinkingMarkDraw
# WHAT IT DOES: Draws the picture eight frames out of sixteen.
# HOW: By bit 3 of the frame count.
# Entry: the object. Exit: nothing.
.section .text.BlinkingMarkDraw, "ax", @progbits
.globl BlinkingMarkDraw
BlinkingMarkDraw:
    lui $t6, %hi(frames_built)
    lh $t6, %lo(frames_built)($t6)
    addiu $sp, $sp, -0x18
    andi $t7, $t6, 0x8
    sw $ra, 0x14($sp)
    beq $t7, $zero, 1f
     sw $a0, 0x18($sp)
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    li $a0, 0x20
    li $a1, 0x4A
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x5B
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057E60 BlinkingMarkUpdate
# WHAT IT DOES: Has the blinking picture drawn, every frame.
# HOW: Puts BlinkingMarkDraw on the picture list.
# Entry: the object. Exit: nothing.
.section .text.BlinkingMarkUpdate, "ax", @progbits
.globl BlinkingMarkUpdate
BlinkingMarkUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(BlinkingMarkDraw)
    addiu $a1, $a1, %lo(BlinkingMarkDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
