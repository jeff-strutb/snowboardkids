# The two signs in the middle of the screen that start a race.

.set noreorder
.set noat
.set nomacro

# @routine 80069890 StartSignDrawFirst
# WHAT IT DOES: Draws the first sign.
# HOW: Picture 0x3F, shrunk while it opens or closes.
# Entry: the object. Exit: nothing.
.section .text.StartSignDrawFirst, "ax", @progbits
.globl StartSignDrawFirst
StartSignDrawFirst:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $a0, 0x20($sp)
    lh $t7, 0x18($a0)
    lui $a0, %hi(loaded_blocks+0x38)
    beq $t7, $zero, 1f
     nop
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lw $t8, 0x20($sp)
    li $a0, -0x34
    lh $t9, 0x18($t8)
    li $a1, -0xC
    move $a2, $v0
    li $a3, 0x3F
    jal SpriteDrawShrunk
     sw $t9, 0x10($sp)
    b 2f
     lw $ra, 0x1C($sp)
1:
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x34
    li $a1, -0xC
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x3F
    lw $ra, 0x1C($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80069914 StartSignDrawSecond
# WHAT IT DOES: Draws the second sign.
# HOW: Picture 0x40, shrunk while it opens or closes.
# Entry: the object. Exit: nothing.
.section .text.StartSignDrawSecond, "ax", @progbits
.globl StartSignDrawSecond
StartSignDrawSecond:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $a0, 0x20($sp)
    lh $t7, 0x18($a0)
    lui $a0, %hi(loaded_blocks+0x38)
    beq $t7, $zero, 1f
     nop
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    lw $t8, 0x20($sp)
    li $a0, -0x20
    lh $t9, 0x18($t8)
    li $a1, -0xC
    move $a2, $v0
    li $a3, 0x40
    jal SpriteDrawShrunk
     sw $t9, 0x10($sp)
    b 2f
     lw $ra, 0x1C($sp)
1:
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x20
    li $a1, -0xC
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x40
    lw $ra, 0x1C($sp)
2:
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80069998 StartSignCloseSecond
# WHAT IT DOES: Closes the second sign and removes the object.
# HOW: One step smaller each frame, gone at the fourth.
# Entry: the object. Exit: nothing.
.section .text.StartSignCloseSecond, "ax", @progbits
.globl StartSignCloseSecond
StartSignCloseSecond:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x18($a0)
    li $at, 0x4
    addiu $t7, $t6, 0x1
    sh $t7, 0x18($a0)
    lh $t8, 0x18($a0)
    move $a2, $a0
    bne $t8, $at, 1f
     lui $a1, %hi(StartSignDrawSecond)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(front_draw_list)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(StartSignDrawSecond)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800699F0 StartSignShowSecond
# WHAT IT DOES: Opens the second sign, shows it and starts the race.
# HOW: One step larger each frame; when the wait is over it clears bit 0 of
#   the race's flags, which holds everybody at the start.
# Entry: the object. Exit: nothing.
.section .text.StartSignShowSecond, "ax", @progbits
.globl StartSignShowSecond
StartSignShowSecond:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x18($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     addiu $t6, $v0, -0x1
    sh $t6, 0x18($a0)
1:
    lhu $t7, 0x1A($a2)
    lui $v0, %hi(scene_signal)
    addiu $t8, $t7, -0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $zero, 2f
     sh $t8, 0x1A($a2)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t0, 0x0($v0)
    li $at, -0x2
    lui $a1, %hi(StartSignCloseSecond)
    and $t1, $t0, $at
    sw $t1, 0x0($v0)
    addiu $a1, $a1, %lo(StartSignCloseSecond)
    move $a0, $a2
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
2:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(StartSignDrawSecond)
    addiu $a1, $a1, %lo(StartSignDrawSecond)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80069A78 StartSignCloseFirst
# WHAT IT DOES: Closes the first sign and goes over to the second.
# HOW: One step smaller each frame; at the fourth comes sound 0x4C and the
#   second sign for 20 frames.
# Entry: the object. Exit: nothing.
.section .text.StartSignCloseFirst, "ax", @progbits
.globl StartSignCloseFirst
StartSignCloseFirst:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x18($a0)
    move $a2, $a0
    addiu $t7, $t6, 0x1
    sh $t7, 0x18($a0)
    lh $t8, 0x18($a0)
    li $at, 0x4
    bne $t8, $at, 1f
     li $a0, 0x4C
    li $a1, 0x5A
    jal SoundPlay
     sw $a2, 0x18($sp)
    lw $a0, 0x18($sp)
    li $t9, 0x14
    lui $a1, %hi(StartSignShowSecond)
    addiu $a1, $a1, %lo(StartSignShowSecond)
    jal ObjectSetUpdate
     sh $t9, 0x1A($a0)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(StartSignDrawFirst)
    addiu $a1, $a1, %lo(StartSignDrawFirst)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80069AF0 StartSignShowFirst
# WHAT IT DOES: Opens the first sign and shows it.
# HOW: One step larger each frame; closes it when the wait is over.
# Entry: the object. Exit: nothing.
.section .text.StartSignShowFirst, "ax", @progbits
.globl StartSignShowFirst
StartSignShowFirst:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x18($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     addiu $t6, $v0, -0x1
    sh $t6, 0x18($a0)
1:
    lhu $t7, 0x1A($a2)
    move $a0, $a2
    addiu $t8, $t7, -0x1
    andi $t9, $t8, 0xFFFF
    bne $t9, $zero, 2f
     sh $t8, 0x1A($a2)
    lui $a1, %hi(StartSignCloseFirst)
    addiu $a1, $a1, %lo(StartSignCloseFirst)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
2:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(StartSignDrawFirst)
    addiu $a1, $a1, %lo(StartSignDrawFirst)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80069B60 StartSignWait
# WHAT IT DOES: Waits a little before the first sign.
# HOW: Then sound 0x4B and the sign, for 60 frames.
# Entry: the object. Exit: nothing.
.section .text.StartSignWait, "ax", @progbits
.globl StartSignWait
StartSignWait:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x1A($a0)
    move $a2, $a0
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $zero, 1f
     sh $t7, 0x1A($a0)
    li $a0, 0x4B
    li $a1, 0x5A
    jal SoundPlay
     sw $a2, 0x18($sp)
    lw $a0, 0x18($sp)
    li $t9, 0x4
    li $t0, 0x3C
    lui $a1, %hi(StartSignShowFirst)
    addiu $a1, $a1, %lo(StartSignShowFirst)
    sh $t9, 0x18($a0)
    jal ObjectSetUpdate
     sh $t0, 0x1A($a0)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80069BC0 StartSignsInit
# WHAT IT DOES: Sets up the start signs.
# HOW: Twenty frames pass before the first one.
# Entry: the object. Exit: nothing.
.section .text.StartSignsInit, "ax", @progbits
.globl StartSignsInit
StartSignsInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x14
    lui $a1, %hi(StartSignWait)
    sh $t6, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(StartSignWait)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
