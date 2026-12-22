# The player's place with the rider's picture, shown once a wait is over.

.set noreorder
.set noat
.set nomacro

# @routine 8005E5B4 PlacePictureDraw
# WHAT IT DOES: Draws the place the player is at, and the rider.
# HOW: Four pictures, for the first place too.
# Entry: the object. Exit: nothing.
.section .text.PlacePictureDraw, "ax", @progbits
.globl PlacePictureDraw
PlacePictureDraw:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    lui $a0, %hi(loaded_blocks+0x3E)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x68
    li $a1, -0x2C
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4D
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lui $a3, %hi(riders+0x509)
    lb $a3, %lo(riders+0x509)($a3)
    li $a0, -0x42
    andi $t6, $a3, 0xFFFF
    move $a3, $t6
    li $a1, -0xC
    jal SpriteDraw
     move $a2, $v0
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lui $a3, %hi(riders+0x509)
    lb $a3, %lo(riders+0x509)($a3)
    li $a0, -0x22
    addiu $a3, $a3, 0x48
    andi $t7, $a3, 0xFFFF
    move $a3, $t7
    li $a1, 0x4
    jal SpriteDraw
     move $a2, $v0
    lui $a0, %hi(loaded_blocks+0x3E)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    jal MemoryAddress
     nop
    lui $a3, %hi(riders+0x10)
    lbu $a3, %lo(riders+0x10)($a3)
    li $a0, -0x68
    addiu $a3, $a3, 0x91
    andi $t8, $a3, 0xFFFF
    move $a3, $t8
    li $a1, 0x6
    jal SpriteDraw
     move $a2, $v0
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005E68C PlacePictureUpdate
# WHAT IT DOES: Waits, then has the place drawn every frame.
# HOW: Counts its argument down.
# Entry: the object. Exit: nothing.
.section .text.PlacePictureUpdate, "ax", @progbits
.globl PlacePictureUpdate
PlacePictureUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $v0, 0x10($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     lui $a1, %hi(PlacePictureDraw)
    addiu $t6, $v0, -0x1
    b 2f
     sh $t6, 0x10($a0)
1:
    lui $a0, %hi(front_draw_list)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(PlacePictureDraw)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
