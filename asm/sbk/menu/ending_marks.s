# The small marks of the ending: little animated pictures that pop up beside
# the riders. Each is an object of its own, made at a place or beside a rider,
# that steps through its pictures and gives itself back. All are drawn from
# the ending's set of small pictures.

.set noreorder
.set noat
.set nomacro

# @routine 8003BEF0 EndBurstDraw
# WHAT IT DOES: Draws a burst beside a rider.
# HOW: Pictures 0x32 to 0x34 of the set, by its frame.
# Entry: the mark. Exit: nothing.
.section .text.EndBurstDraw, "ax", @progbits
.globl EndBurstDraw
EndBurstDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s0)
    lh $t7, 0x1C($s0)
    lh $t0, 0x1A($s0)
    lh $t1, 0x1E($s0)
    lhu $a3, 0x20($s0)
    addu $a0, $t6, $t7
    li $t6, 0x20
    li $t5, 0x20
    sw $t5, 0x10($sp)
    sw $t6, 0x14($sp)
    lbu $t7, 0x25($s0)
    addu $a1, $t0, $t1
    addiu $a3, $a3, 0x32
    andi $t4, $a3, 0xFFFF
    sll $t2, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t2, 16
    move $a3, $t4
    sw $zero, 0x1C($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     sw $t7, 0x18($sp)
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8003BF7C EndBurstRun
# WHAT IT DOES: Runs a burst beside a rider.
# HOW: Follows the rider. Three pictures of three frames each, then it is
#   given back.
# Entry: the mark. Exit: nothing.
.section .text.EndBurstRun, "ax", @progbits
.globl EndBurstRun
EndBurstRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    lbu $a0, 0x26($a0)
    jal FigureFind
     sw $a2, 0x18($sp)
    lw $t6, 0x23C($v0)
    lui $v1, 0x2                         # 0x00024000
    ori $v1, $v1, 0x4000
    div $zero, $t6, $v1
    lw $a2, 0x18($sp)
    li $a0, 0x3
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 2f
     nop
    break 6
2:
    lhu $t1, 0x22($a2)
    lui $a1, %hi(EndBurstDraw)
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xFFFF
    addiu $a1, $a1, %lo(EndBurstDraw)
    mflo $t7
    sh $t7, 0x18($a2)
    lw $t8, 0x240($v0)
    sh $t2, 0x22($a2)
    div $zero, $t8, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 4f
     nop
    break 6
4:
    mflo $t9
    subu $t0, $zero, $t9
    bne $a0, $t3, 5f
     sh $t0, 0x1A($a2)
    lhu $t4, 0x20($a2)
    sh $zero, 0x22($a2)
    addiu $t5, $t4, 0x1
    sh $t5, 0x20($a2)
5:
    lhu $t6, 0x20($a2)
    nop
    bne $a0, $t6, 6f
     nop
    jal ObjectFree
     move $a0, $a2
    b 7f
     lw $ra, 0x14($sp)
6:
    lui $a0, %hi(front_draw_list)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
7:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C078 EndBurstInit
# WHAT IT DOES: Starts a burst beside a rider.
# HOW: No picture shown yet.
# Entry: the mark. Exit: nothing.
.section .text.EndBurstInit, "ax", @progbits
.globl EndBurstInit
EndBurstInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(EndBurstRun)
    sh $zero, 0x22($a0)
    sh $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndBurstRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C0A4 EndBurstMake
# WHAT IT DOES: Makes a burst beside a rider.
# HOW: Does not look whether there was an object to be had.
# Entry: its place from the rider, the rider, and whether the picture is
#   flipped. Exit: nothing; menu_object_a is the object.
.section .text.EndBurstMake, "ax", @progbits
.globl EndBurstMake
EndBurstMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(EndBurstInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(EndBurstInit)
    li $a2, 0x63
    jal ObjectMake
     move $a1, $zero
    lui $a0, %hi(menu_object_a)
    lh $t6, 0x1A($sp)
    addiu $a0, $a0, %lo(menu_object_a)
    sw $v0, 0x0($a0)
    sh $t6, 0x1C($v0)
    lh $t7, 0x1E($sp)
    nop
    sh $t7, 0x1E($v0)
    lbu $t8, 0x23($sp)
    nop
    sb $t8, 0x26($v0)
    lbu $t9, 0x27($sp)
    nop
    sb $t9, 0x25($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C118 EndJumpMarkDraw
# WHAT IT DOES: Draws the picture that jumps between three places.
# HOW: Picture 0xF of the set, at the place it has got to.
# Entry: the mark. Exit: nothing.
.section .text.EndJumpMarkDraw, "ax", @progbits
.globl EndJumpMarkDraw
EndJumpMarkDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $t0, 0x28($sp)
    li $t8, 0x20
    lhu $t6, 0x24($t0)
    li $t9, 0x20
    sll $t7, $t6, 1
    addu $v1, $t0, $t7
    lh $a0, 0x18($v1)
    lh $a1, 0x1E($v1)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0xF
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003C180 EndJumpMarkRun
# WHAT IT DOES: Runs the picture that jumps between three places.
# HOW: Goes on to the next place every 30 frames, stays at the last, and is
#   given back after 105.
# Entry: the mark. Exit: nothing.
.section .text.EndJumpMarkRun, "ax", @progbits
.globl EndJumpMarkRun
EndJumpMarkRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x26($a0)
    li $at, 0x1E
    addiu $t7, $t6, 0x1
    andi $v0, $t7, 0xFFFF
    div $zero, $v0, $at
    lui $a1, %hi(EndJumpMarkDraw)
    move $a2, $a0
    sh $t7, 0x26($a0)
    addiu $a1, $a1, %lo(EndJumpMarkDraw)
    mfhi $t8
    bne $t8, $zero, 2f
     li $at, 0x69
    lhu $v1, 0x24($a0)
    nop
    slti $at, $v1, 0x2
    beq $at, $zero, 1f
     addiu $t9, $v1, 0x1
    sh $t9, 0x24($a0)
    andi $v0, $t7, 0xFFFF
1:
    li $at, 0x69
2:
    bne $v0, $at, 3f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 4f
     lw $ra, 0x14($sp)
3:
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C208 EndJumpMarkInit
# WHAT IT DOES: Starts the picture that jumps between three places.
# HOW: The places lie close together at the top left.
# Entry: the mark. Exit: nothing.
.section .text.EndJumpMarkInit, "ax", @progbits
.globl EndJumpMarkInit
EndJumpMarkInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x38
    li $t7, -0x5A
    li $t8, -0x30
    li $t9, -0x5D
    li $t0, -0x28
    li $t1, -0x56
    lui $a1, %hi(EndJumpMarkRun)
    sh $t6, 0x1C($a0)
    sh $t7, 0x22($a0)
    sh $t8, 0x18($a0)
    sh $t9, 0x1E($a0)
    sh $t0, 0x1A($a0)
    sh $t1, 0x20($a0)
    sh $zero, 0x26($a0)
    sh $zero, 0x24($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndJumpMarkRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C264 EndSlowMarkDraw
# WHAT IT DOES: Draws the slow mark beside a rider.
# HOW: Pictures 0x10 to 0x13 of the set, by its frame.
# Entry: the mark. Exit: nothing.
.section .text.EndSlowMarkDraw, "ax", @progbits
.globl EndSlowMarkDraw
EndSlowMarkDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s0)
    lh $t7, 0x1C($s0)
    lh $t0, 0x1A($s0)
    lh $t1, 0x1E($s0)
    lhu $a3, 0x20($s0)
    addu $a0, $t6, $t7
    addu $a1, $t0, $t1
    addiu $a3, $a3, 0x10
    andi $t4, $a3, 0xFFFF
    sll $t2, $a1, 16
    sll $t8, $a0, 16
    li $t6, 0x20
    li $t5, 0x20
    sw $t5, 0x10($sp)
    sw $t6, 0x14($sp)
    sra $a0, $t8, 16
    sra $a1, $t2, 16
    move $a3, $t4
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8003C2EC EndSlowMarkRun
# WHAT IT DOES: Runs the slow mark beside a rider.
# HOW: Follows the rider. Four pictures of eight frames each, over and over
#   until step 0x2F of the scene.
# Entry: the mark. Exit: nothing.
.section .text.EndSlowMarkRun, "ax", @progbits
.globl EndSlowMarkRun
EndSlowMarkRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    lbu $a0, 0x26($a0)
    jal FigureFind
     sw $a2, 0x18($sp)
    lw $t6, 0x23C($v0)
    lui $v1, 0x2                         # 0x00024000
    ori $v1, $v1, 0x4000
    div $zero, $t6, $v1
    lw $a2, 0x18($sp)
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 2f
     nop
    break 6
2:
    lhu $t1, 0x22($a2)
    lui $a0, %hi(front_draw_list)
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xFFFF
    addiu $a0, $a0, %lo(front_draw_list)
    lui $a1, %hi(EndSlowMarkDraw)
    mflo $t7
    sh $t7, 0x18($a2)
    lw $t8, 0x240($v0)
    sh $t2, 0x22($a2)
    div $zero, $t8, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 4f
     nop
    break 6
4:
    li $at, 0x8
    lui $t8, %hi(ending_step)
    mflo $t9
    subu $t0, $zero, $t9
    bne $t3, $at, 5f
     sh $t0, 0x1A($a2)
    lhu $t4, 0x20($a2)
    sh $zero, 0x22($a2)
    addiu $t6, $t4, 0x1
    sh $t6, 0x20($a2)
    andi $t7, $t6, 0x3
    sh $t7, 0x20($a2)
5:
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x2F
    bne $t8, $at, 6f
     nop
    jal ObjectFree
     move $a0, $a2
    b 7f
     lw $ra, 0x14($sp)
6:
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(EndSlowMarkDraw)
    lw $ra, 0x14($sp)
7:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C3F4 EndSlowMarkInit
# WHAT IT DOES: Starts the slow mark beside a rider.
# HOW: No picture shown yet.
# Entry: the mark. Exit: nothing.
.section .text.EndSlowMarkInit, "ax", @progbits
.globl EndSlowMarkInit
EndSlowMarkInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(EndSlowMarkRun)
    sh $zero, 0x22($a0)
    sh $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndSlowMarkRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C420 EndSlowMarkMake
# WHAT IT DOES: Makes the slow mark beside a rider.
# HOW: Does not look whether there was an object to be had.
# Entry: its place from the rider, and the rider. Exit: nothing; menu_object_a
#   is the object.
.section .text.EndSlowMarkMake, "ax", @progbits
.globl EndSlowMarkMake
EndSlowMarkMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(EndSlowMarkInit)
    addiu $a0, $a0, %lo(EndSlowMarkInit)
    li $a2, 0x63
    jal ObjectMake
     move $a1, $zero
    lui $a0, %hi(menu_object_a)
    lh $t6, 0x1A($sp)
    addiu $a0, $a0, %lo(menu_object_a)
    sw $v0, 0x0($a0)
    sh $t6, 0x1C($v0)
    lh $t7, 0x1E($sp)
    nop
    sh $t7, 0x1E($v0)
    lbu $t8, 0x23($sp)
    nop
    sb $t8, 0x26($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C484 EndPairDraw
# WHAT IT DOES: Draws the pair: a small picture and one drawn half as wide
#   again, in two layers.
# HOW: The first layer goes through a translucent mode of its own and is
#   there from frame 1 on; the second, drawn plain, up to frame 11.
#   Picture 0x31, the small one, is always there.
# Entry: the mark. Exit: nothing.
.section .text.EndPairDraw, "ax", @progbits
.globl EndPairDraw
EndPairDraw:
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
    lw $v0, 0x0($v1)
    addiu $sp, $sp, -0x30
    addiu $t6, $v0, 0x8
    sw $ra, 0x2C($sp)
    sw $s0, 0x28($sp)
    sw $t6, 0x0($v1)
    lui $t7, 0xE700                      # 0xE7000000
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t9, 0xFC11                      # 0xFC119623
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($v1)
    lui $t1, 0xFF2F                      # 0xFF2FFFFF
    ori $t1, $t1, 0xFFFF
    ori $t9, $t9, 0x9623
    sw $t9, 0x0($v0)
    sw $t1, 0x4($v0)
    lw $v0, 0x0($v1)
    lui $t3, 0xB900                      # 0xB900031D
    addiu $t2, $v0, 0x8
    sw $t2, 0x0($v1)
    lui $t4, 0x50                        # 0x00504240
    ori $t4, $t4, 0x4240
    ori $t3, $t3, 0x31D
    sw $t3, 0x0($v0)
    sw $t4, 0x4($v0)
    lw $v0, 0x0($v1)
    li $t7, -0x60
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($v1)
    lui $t6, 0xFA00                      # 0xFA000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    lhu $t8, 0x20($a0)
    move $s0, $a0
    beq $t8, $zero, 1f
     lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lhu $a3, 0x20($s0)
    lh $a0, 0x1C($s0)
    lh $a1, 0x1E($s0)
    addiu $a3, $a3, 0x24
    andi $t9, $a3, 0xFFFF
    li $t1, 0x30
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    move $a3, $t9
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lui $v1, %hi(gfx_next)
    addiu $v1, $v1, %lo(gfx_next)
1:
    lw $v0, 0x0($v1)
    lui $t5, %hi(flat_dl)
    addiu $t3, $v0, 0x8
    sw $t3, 0x0($v1)
    addiu $t5, $t5, %lo(flat_dl)
    lui $t4, 0x600                       # 0x06000000
    sw $t4, 0x0($v0)
    sw $t5, 0x4($v0)
    lhu $t6, 0x20($s0)
    lui $a0, %hi(menu_sprites_block)
    slti $at, $t6, 0xC
    beq $at, $zero, 2f
     nop
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lhu $a3, 0x20($s0)
    lh $a0, 0x1C($s0)
    lh $a1, 0x1E($s0)
    addiu $a3, $a3, 0x25
    andi $t7, $a3, 0xFFFF
    li $t8, 0x30
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    move $a3, $t7
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
2:
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x31
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8003C634 EndPairRun
# WHAT IT DOES: Runs the pair.
# HOW: A frame every third. The wide picture opens up to frame 4, goes
#   three times through frames 4 to 7, and then on to frame 13, where the
#   pair is given back.
# Entry: the mark. Exit: nothing.
.section .text.EndPairRun, "ax", @progbits
.globl EndPairRun
EndPairRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x22($a0)
    li $a1, 0x3
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    move $a2, $a0
    bne $a1, $t8, 4f
     sh $t7, 0x22($a0)
    lhu $t9, 0x20($a0)
    lbu $v1, 0x26($a0)
    addiu $t0, $t9, 0x1
    sh $zero, 0x22($a0)
    sh $t0, 0x20($a0)
    beq $v1, $zero, 1f
     move $v0, $v1
    li $at, 0x1
    beq $v0, $at, 2f
     li $at, 0x2
    beq $v0, $at, 4f
     nop
    b 5f
     lhu $t0, 0x20($a2)
1:
    lhu $t1, 0x20($a2)
    li $at, 0x4
    bne $t1, $at, 4f
     addiu $t2, $v1, 0x1
    b 4f
     sb $t2, 0x26($a2)
2:
    lhu $t3, 0x20($a2)
    li $at, 0x8
    bne $t3, $at, 4f
     nop
    lhu $t4, 0x24($a2)
    li $t9, 0x4
    addiu $t5, $t4, 0x1
    andi $t6, $t5, 0xFFFF
    bne $a1, $t6, 3f
     sh $t5, 0x24($a2)
    lbu $t7, 0x26($a2)
    nop
    addiu $t8, $t7, 0x1
    b 4f
     sb $t8, 0x26($a2)
3:
    sh $t9, 0x20($a2)
4:
    lhu $t0, 0x20($a2)
5:
    li $at, 0xD
    bne $t0, $at, 6f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 7f
     lw $ra, 0x14($sp)
6:
    lui $a1, %hi(EndPairDraw)
    addiu $a1, $a1, %lo(EndPairDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
7:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C728 EndPairInit
# WHAT IT DOES: Starts the pair.
# HOW: At the top left.
# Entry: the mark. Exit: nothing.
.section .text.EndPairInit, "ax", @progbits
.globl EndPairInit
EndPairInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x3D
    li $t7, -0x63
    li $t8, -0x4E
    li $t9, -0x6C
    lui $a1, %hi(EndPairRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sh $t9, 0x1E($a0)
    sh $zero, 0x22($a0)
    sh $zero, 0x24($a0)
    sh $zero, 0x20($a0)
    sb $zero, 0x26($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndPairRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C77C EndFloatMarkDraw
# WHAT IT DOES: Draws the mark that floats up.
# HOW: Pictures 9 to 14 of the set, by its frame.
# Entry: the mark. Exit: nothing.
.section .text.EndFloatMarkDraw, "ax", @progbits
.globl EndFloatMarkDraw
EndFloatMarkDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x28($sp)
    li $t7, 0x20
    lhu $a3, 0x1C($v1)
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    addiu $a3, $a3, 0x9
    andi $t6, $a3, 0xFFFF
    li $t8, 0x20
    sw $t8, 0x14($sp)
    move $a3, $t6
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    sw $t7, 0x10($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003C7E4 EndFloatMarkRun
# WHAT IT DOES: Runs the mark that floats up.
# HOW: A point right and a point up every frame; six pictures of three
#   frames each, then it is given back.
# Entry: the mark. Exit: nothing.
.section .text.EndFloatMarkRun, "ax", @progbits
.globl EndFloatMarkRun
EndFloatMarkRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t0, 0x1E($a0)
    lh $t6, 0x18($a0)
    lh $t8, 0x1A($a0)
    addiu $t1, $t0, 0x1
    andi $t2, $t1, 0xFFFF
    li $at, 0x3
    addiu $t7, $t6, 0x1
    addiu $t9, $t8, -0x1
    move $a2, $a0
    sh $t7, 0x18($a0)
    sh $t9, 0x1A($a0)
    bne $t2, $at, 1f
     sh $t1, 0x1E($a0)
    lhu $t3, 0x1C($a0)
    sh $zero, 0x1E($a0)
    addiu $t4, $t3, 0x1
    sh $t4, 0x1C($a0)
1:
    lhu $t5, 0x1C($a2)
    li $at, 0x6
    bne $t5, $at, 2f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 3f
     lw $ra, 0x14($sp)
2:
    lui $a1, %hi(EndFloatMarkDraw)
    addiu $a1, $a1, %lo(EndFloatMarkDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C870 EndFloatMarkInit
# WHAT IT DOES: Starts the mark that floats up.
# HOW: At a set place right of the middle.
# Entry: the mark. Exit: nothing.
.section .text.EndFloatMarkInit, "ax", @progbits
.globl EndFloatMarkInit
EndFloatMarkInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x3B
    li $t7, -0x38
    lui $a1, %hi(EndFloatMarkRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1E($a0)
    sh $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFloatMarkRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003C8AC EndSwingMarkDraw
# WHAT IT DOES: Draws the swinging mark over the second rider.
# HOW: Three pictures from 6 on, to and fro by a table of four frames.
# Entry: the mark. Exit: nothing.
.section .text.EndSwingMarkDraw, "ax", @progbits
.globl EndSwingMarkDraw
EndSwingMarkDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x28($sp)
    lui $a3, %hi(end_swing_mark_frames)
    lhu $t0, 0x1C($v1)
    lh $a0, 0x18($v1)
    sll $t1, $t0, 1
    lh $a1, 0x1A($v1)
    addu $a3, $a3, $t1
    lhu $a3, %lo(end_swing_mark_frames)($a3)
    addiu $a0, $a0, -0xE
    addiu $a1, $a1, -0x50
    addiu $a3, $a3, 0x6
    andi $t2, $a3, 0xFFFF
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    move $a3, $t2
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003C93C EndSwingMarkRun
# WHAT IT DOES: Runs the swinging mark over the second rider.
# HOW: Follows the rider in model slot 1, a frame every third, until step
#   0x12 of the scene.
# Entry: the mark. Exit: nothing.
.section .text.EndSwingMarkRun, "ax", @progbits
.globl EndSwingMarkRun
EndSwingMarkRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    sw $a2, 0x18($sp)
    jal FigureFind
     li $a0, 0x1
    lw $t6, 0x23C($v0)
    lui $v1, 0x2                         # 0x00024000
    ori $v1, $v1, 0x4000
    div $zero, $t6, $v1
    lw $a2, 0x18($sp)
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 2f
     nop
    break 6
2:
    lhu $t1, 0x1E($a2)
    lui $a0, %hi(front_draw_list)
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xFFFF
    addiu $a0, $a0, %lo(front_draw_list)
    lui $a1, %hi(EndSwingMarkDraw)
    mflo $t7
    sh $t7, 0x18($a2)
    lw $t8, 0x240($v0)
    sh $t2, 0x1E($a2)
    div $zero, $t8, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 4f
     nop
    break 6
4:
    li $at, 0x3
    lui $t8, %hi(ending_step)
    mflo $t9
    subu $t0, $zero, $t9
    bne $t3, $at, 5f
     sh $t0, 0x1A($a2)
    lhu $t4, 0x1C($a2)
    sh $zero, 0x1E($a2)
    addiu $t6, $t4, 0x1
    sh $t6, 0x1C($a2)
    andi $t7, $t6, 0x3
    sh $t7, 0x1C($a2)
5:
    lhu $t8, %lo(ending_step)($t8)
    li $at, 0x12
    bne $t8, $at, 6f
     nop
    jal ObjectFree
     move $a0, $a2
    b 7f
     lw $ra, 0x14($sp)
6:
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(EndSwingMarkDraw)
    lw $ra, 0x14($sp)
7:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CA44 EndSwingMarkInit
# WHAT IT DOES: Starts the swinging mark over the second rider.
# HOW: No picture shown yet.
# Entry: the mark. Exit: nothing.
.section .text.EndSwingMarkInit, "ax", @progbits
.globl EndSwingMarkInit
EndSwingMarkInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(EndSwingMarkRun)
    sh $zero, 0x1E($a0)
    sh $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndSwingMarkRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CA70 EndFlashDraw
# WHAT IT DOES: Draws the flash.
# HOW: Pictures 0x14 to 0x18 of the set, by its frame.
# Entry: the mark. Exit: nothing.
.section .text.EndFlashDraw, "ax", @progbits
.globl EndFlashDraw
EndFlashDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x28($sp)
    li $t7, 0x20
    lhu $a3, 0x1C($v1)
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    addiu $a3, $a3, 0x14
    andi $t6, $a3, 0xFFFF
    li $t8, 0x20
    sw $t8, 0x14($sp)
    move $a3, $t6
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    sw $t7, 0x10($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003CAD8 EndFlashRun
# WHAT IT DOES: Runs the flash.
# HOW: Five pictures of two frames each, then it is given back.
# Entry: the mark. Exit: nothing.
.section .text.EndFlashRun, "ax", @progbits
.globl EndFlashRun
EndFlashRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x1E($a0)
    li $at, 0x2
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    move $a2, $a0
    bne $t8, $at, 1f
     sh $t7, 0x1E($a0)
    lhu $t9, 0x1C($a0)
    sh $zero, 0x1E($a0)
    addiu $t0, $t9, 0x1
    sh $t0, 0x1C($a0)
1:
    lhu $t1, 0x1C($a2)
    li $at, 0x5
    bne $t1, $at, 2f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 3f
     lw $ra, 0x14($sp)
2:
    lui $a1, %hi(EndFlashDraw)
    addiu $a1, $a1, %lo(EndFlashDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CB4C EndFlashInit
# WHAT IT DOES: Starts the flash.
# HOW: No picture shown yet.
# Entry: the mark. Exit: nothing.
.section .text.EndFlashInit, "ax", @progbits
.globl EndFlashInit
EndFlashInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(EndFlashRun)
    sh $zero, 0x1E($a0)
    sh $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndFlashRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CB78 EndFlashMake
# WHAT IT DOES: Makes the flash.
# HOW: Does not look whether there was an object to be had.
# Entry: its place on the screen. Exit: nothing; menu_object_a is the object.
.section .text.EndFlashMake, "ax", @progbits
.globl EndFlashMake
EndFlashMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    lui $a0, %hi(EndFlashInit)
    addiu $a0, $a0, %lo(EndFlashInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(menu_object_a)
    lh $t6, 0x1A($sp)
    addiu $a0, $a0, %lo(menu_object_a)
    sw $v0, 0x0($a0)
    sh $t6, 0x18($v0)
    lh $t7, 0x1E($sp)
    nop
    sh $t7, 0x1A($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CBCC EndTrailDraw
# WHAT IT DOES: Draws the trail beside a rider.
# HOW: Pictures 0x20 to 0x24 of the set, by its frame.
# Entry: the mark. Exit: nothing.
.section .text.EndTrailDraw, "ax", @progbits
.globl EndTrailDraw
EndTrailDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s0)
    lh $t7, 0x1C($s0)
    lh $t0, 0x1A($s0)
    lh $t1, 0x1E($s0)
    lhu $a3, 0x20($s0)
    addu $a0, $t6, $t7
    li $t6, 0x20
    li $t5, 0x20
    sw $t5, 0x10($sp)
    sw $t6, 0x14($sp)
    lbu $t7, 0x25($s0)
    addu $a1, $t0, $t1
    addiu $a3, $a3, 0x20
    andi $t4, $a3, 0xFFFF
    sll $t2, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t2, 16
    move $a3, $t4
    sw $zero, 0x1C($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     sw $t7, 0x18($sp)
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8003CC58 EndTrailRun
# WHAT IT DOES: Runs the trail beside a rider.
# HOW: Follows the rider. Five pictures of four frames each, over and over
#   until the flag of that rider is set.
# Entry: the mark. Exit: nothing.
.section .text.EndTrailRun, "ax", @progbits
.globl EndTrailRun
EndTrailRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a2, $a0
    lbu $a0, 0x26($a0)
    jal FigureFind
     sw $a2, 0x18($sp)
    lw $t6, 0x23C($v0)
    lui $v1, 0x2                         # 0x00024000
    ori $v1, $v1, 0x4000
    div $zero, $t6, $v1
    lw $a2, 0x18($sp)
    bne $v1, $zero, 1f
     nop
    break 7
1:
    li $at, -0x1
    bne $v1, $at, 2f
     lui $at, 0x8000                      # 0x80000000
    bne $t6, $at, 2f
     nop
    break 6
2:
    lhu $t1, 0x22($a2)
    lui $a0, %hi(front_draw_list)
    addiu $t2, $t1, 0x1
    andi $t3, $t2, 0xFFFF
    addiu $a0, $a0, %lo(front_draw_list)
    lui $a1, %hi(EndTrailDraw)
    mflo $t7
    sh $t7, 0x18($a2)
    lw $t8, 0x240($v0)
    sh $t2, 0x22($a2)
    div $zero, $t8, $v1
    bne $v1, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $v1, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $t8, $at, 4f
     nop
    break 6
4:
    li $at, 0x4
    mflo $t9
    subu $t0, $zero, $t9
    bne $t3, $at, 5f
     sh $t0, 0x1A($a2)
    lhu $t4, 0x20($a2)
    li $at, 0x5
    addiu $t5, $t4, 0x1
    andi $t6, $t5, 0xFFFF
    sh $zero, 0x22($a2)
    bne $t6, $at, 5f
     sh $t5, 0x20($a2)
    sh $zero, 0x20($a2)
5:
    lbu $t7, 0x26($a2)
    lui $t8, %hi(end_trail_off)
    addu $t8, $t8, $t7
    lbu $t8, %lo(end_trail_off)($t8)
    nop
    bne $t8, $zero, 6f
     nop
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(EndTrailDraw)
    b 7f
     lw $ra, 0x14($sp)
6:
    jal ObjectFree
     move $a0, $a2
    lw $ra, 0x14($sp)
7:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CD70 EndTrailInit
# WHAT IT DOES: Starts the trail beside a rider.
# HOW: No picture shown yet.
# Entry: the mark. Exit: nothing.
.section .text.EndTrailInit, "ax", @progbits
.globl EndTrailInit
EndTrailInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(EndTrailRun)
    sh $zero, 0x22($a0)
    sh $zero, 0x20($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndTrailRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CD9C EndTrailMake
# WHAT IT DOES: Makes the trail beside a rider.
# HOW: Does not look whether there was an object to be had.
# Entry: its place from the rider, the rider, and whether the picture is
#   flipped. Exit: nothing; menu_object_a is the object.
.section .text.EndTrailMake, "ax", @progbits
.globl EndTrailMake
EndTrailMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(EndTrailInit)
    sw $a3, 0x24($sp)
    addiu $a0, $a0, %lo(EndTrailInit)
    li $a2, 0x64
    jal ObjectMake
     move $a1, $zero
    lui $a0, %hi(menu_object_a)
    lh $t6, 0x1A($sp)
    addiu $a0, $a0, %lo(menu_object_a)
    sw $v0, 0x0($a0)
    sh $t6, 0x1C($v0)
    lh $t7, 0x1E($sp)
    nop
    sh $t7, 0x1E($v0)
    lbu $t8, 0x23($sp)
    nop
    sb $t8, 0x26($v0)
    lbu $t9, 0x27($sp)
    nop
    sb $t9, 0x25($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CE10 EndStillTrailDraw
# WHAT IT DOES: Draws the trail at a set place.
# HOW: Pictures 0x20 to 0x24 of the set, by its frame.
# Entry: the mark. Exit: nothing.
.section .text.EndStillTrailDraw, "ax", @progbits
.globl EndStillTrailDraw
EndStillTrailDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x28($sp)
    li $t7, 0x20
    lhu $a3, 0x1C($v1)
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    addiu $a3, $a3, 0x20
    andi $t6, $a3, 0xFFFF
    li $t8, 0x20
    sw $t8, 0x14($sp)
    move $a3, $t6
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    sw $t7, 0x10($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003CE78 EndStillTrailRun
# WHAT IT DOES: Runs the trail at a set place.
# HOW: Five pictures of four frames each, over and over until step 7 of the
#   scene.
# Entry: the mark. Exit: nothing.
.section .text.EndStillTrailRun, "ax", @progbits
.globl EndStillTrailRun
EndStillTrailRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x1E($a0)
    li $at, 0x4
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    move $a2, $a0
    bne $t8, $at, 1f
     sh $t7, 0x1E($a0)
    lhu $t9, 0x1C($a0)
    li $at, 0x5
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0xFFFF
    sh $zero, 0x1E($a0)
    bne $t1, $at, 1f
     sh $t0, 0x1C($a0)
    sh $zero, 0x1C($a0)
1:
    lui $t2, %hi(ending_step)
    lhu $t2, %lo(ending_step)($t2)
    li $at, 0x7
    beq $t2, $at, 2f
     lui $a0, %hi(front_draw_list)
    lui $a1, %hi(EndStillTrailDraw)
    addiu $a1, $a1, %lo(EndStillTrailDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    b 3f
     lw $ra, 0x14($sp)
2:
    jal ObjectFree
     move $a0, $a2
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CF00 EndStillTrailInit
# WHAT IT DOES: Starts the trail at a set place. Nothing is known to reach
#   it.
# HOW: Above the middle of the screen.
# Entry: the mark. Exit: nothing.
.section .text.EndStillTrailInit, "ax", @progbits
.globl EndStillTrailInit
EndStillTrailInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x14
    li $t7, -0x59
    lui $a1, %hi(EndStillTrailRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1E($a0)
    sh $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndStillTrailRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003CF3C EndOpenMarkDraw
# WHAT IT DOES: Draws the mark that opens and stays.
# HOW: Pictures 0 to 5 of the set, by its frame.
# Entry: the mark. Exit: nothing.
.section .text.EndOpenMarkDraw, "ax", @progbits
.globl EndOpenMarkDraw
EndOpenMarkDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x28($sp)
    li $t6, 0x20
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    lhu $a3, 0x1C($v1)
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    sw $t6, 0x10($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003CF98 EndOpenMarkRun
# WHAT IT DOES: Runs the mark that opens and stays.
# HOW: A picture a frame up to the sixth, which stays 15 frames. When it is
#   given back it sets the scene to step 3, whatever step that was at.
# Entry: the mark. Exit: the scene step 3 at its end.
.section .text.EndOpenMarkRun, "ax", @progbits
.globl EndOpenMarkRun
EndOpenMarkRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x1C($a0)
    move $a2, $a0
    slti $at, $t6, 0x5
    beq $at, $zero, 1f
     lui $a1, %hi(EndOpenMarkDraw)
    lhu $t7, 0x1E($a0)
    li $at, 0x1
    addiu $t8, $t7, 0x1
    andi $v0, $t8, 0xFFFF
    bne $v0, $at, 2f
     sh $t8, 0x1E($a0)
    lhu $t9, 0x1C($a0)
    sh $zero, 0x1E($a0)
    addiu $t0, $t9, 0x1
    sh $t0, 0x1C($a0)
    b 2f
     andi $v0, $zero, 0xFFFF
1:
    lhu $t1, 0x1E($a2)
    nop
    addiu $t2, $t1, 0x1
    sh $t2, 0x1E($a2)
    andi $v0, $t2, 0xFFFF
2:
    slti $at, $v0, 0xF
    beq $at, $zero, 3f
     lui $a0, %hi(front_draw_list)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(EndOpenMarkDraw)
    b 4f
     lw $ra, 0x14($sp)
3:
    jal ObjectFree
     move $a0, $a2
    li $t3, 0x3
    lui $at, %hi(ending_step)
    sh $t3, %lo(ending_step)($at)
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D03C EndOpenMarkInit
# WHAT IT DOES: Starts the mark that opens and stays.
# HOW: No picture shown yet.
# Entry: the mark. Exit: nothing.
.section .text.EndOpenMarkInit, "ax", @progbits
.globl EndOpenMarkInit
EndOpenMarkInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(EndOpenMarkRun)
    sh $zero, 0x1C($a0)
    sh $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndOpenMarkRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D068 EndOpenMarkMake
# WHAT IT DOES: Makes the mark that opens and stays.
# HOW: Does not look whether there was an object to be had.
# Entry: its place on the screen. Exit: nothing; menu_object_a is the object.
.section .text.EndOpenMarkMake, "ax", @progbits
.globl EndOpenMarkMake
EndOpenMarkMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    lui $a0, %hi(EndOpenMarkInit)
    addiu $a0, $a0, %lo(EndOpenMarkInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(menu_object_a)
    lh $t6, 0x1A($sp)
    addiu $a0, $a0, %lo(menu_object_a)
    sw $v0, 0x0($a0)
    sh $t6, 0x18($v0)
    lh $t7, 0x1E($sp)
    nop
    sh $t7, 0x1A($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D0BC EndLongMarkDraw
# WHAT IT DOES: Draws the mark that opens and stays long.
# HOW: Pictures 0x1C to 0x1F of the set, by its frame.
# Entry: the mark. Exit: nothing.
.section .text.EndLongMarkDraw, "ax", @progbits
.globl EndLongMarkDraw
EndLongMarkDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x28($sp)
    li $t7, 0x20
    lhu $a3, 0x1C($v1)
    lh $a0, 0x18($v1)
    lh $a1, 0x1A($v1)
    addiu $a3, $a3, 0x1C
    andi $t6, $a3, 0xFFFF
    li $t8, 0x20
    sw $t8, 0x14($sp)
    move $a3, $t6
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    sw $t7, 0x10($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003D124 EndLongMarkRun
# WHAT IT DOES: Runs the mark that opens and stays long.
# HOW: Four pictures, two frames to each step; the last stays 18 frames, or
#   180 when its maker asked for it. At its end it moves the scene from
#   step 3 to 4.
# Entry: the mark. Exit: the scene step 4 at its end if it was 3.
.section .text.EndLongMarkRun, "ax", @progbits
.globl EndLongMarkRun
EndLongMarkRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x10($a0)
    move $a2, $a0
    bne $t6, $zero, 1f
     li $v1, 0xB4
    b 1f
     li $v1, 0x12
1:
    lhu $t7, 0x1C($a2)
    lui $a0, %hi(front_draw_list)
    slti $at, $t7, 0x3
    beq $at, $zero, 2f
     addiu $a0, $a0, %lo(front_draw_list)
    lhu $t8, 0x1E($a2)
    li $at, 0x2
    addiu $t9, $t8, 0x1
    andi $v0, $t9, 0xFFFF
    bne $v0, $at, 3f
     sh $t9, 0x1E($a2)
    lhu $t0, 0x1C($a2)
    sh $zero, 0x1E($a2)
    addiu $t1, $t0, 0x1
    sh $t1, 0x1C($a2)
    b 3f
     andi $v0, $zero, 0xFFFF
2:
    lhu $t2, 0x1E($a2)
    nop
    addiu $t3, $t2, 0x1
    sh $t3, 0x1E($a2)
    andi $v0, $t3, 0xFFFF
3:
    slt $at, $v0, $v1
    beq $at, $zero, 4f
     lui $v0, %hi(ending_step)
    lui $a1, %hi(EndLongMarkDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(EndLongMarkDraw)
    b 6f
     lw $ra, 0x14($sp)
4:
    addiu $v0, $v0, %lo(ending_step)
    lhu $t4, 0x0($v0)
    li $at, 0x3
    bne $t4, $at, 5f
     li $t5, 0x4
    sh $t5, 0x0($v0)
5:
    jal ObjectFree
     move $a0, $a2
    lw $ra, 0x14($sp)
6:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D1EC EndLongMarkInit
# WHAT IT DOES: Starts the mark that opens and stays long.
# HOW: No picture shown yet.
# Entry: the mark. Exit: nothing.
.section .text.EndLongMarkInit, "ax", @progbits
.globl EndLongMarkInit
EndLongMarkInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(EndLongMarkRun)
    sh $zero, 0x1C($a0)
    sh $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndLongMarkRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D218 EndLongMarkMake
# WHAT IT DOES: Makes the mark that opens and stays long.
# HOW: Does not look whether there was an object to be had.
# Entry: its place on the screen; stay, 1 to stay long, 0 to go soon. Exit:
#   nothing; menu_object_a is the object.
.section .text.EndLongMarkMake, "ax", @progbits
.globl EndLongMarkMake
EndLongMarkMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    lui $a0, %hi(EndLongMarkInit)
    addiu $a0, $a0, %lo(EndLongMarkInit)
    li $a2, 0x64
    jal ObjectMake
     move $a1, $zero
    lui $a0, %hi(menu_object_a)
    lh $t6, 0x1A($sp)
    addiu $a0, $a0, %lo(menu_object_a)
    sw $v0, 0x0($a0)
    sh $t6, 0x18($v0)
    lh $t7, 0x1E($sp)
    nop
    sh $t7, 0x1A($v0)
    lbu $t8, 0x23($sp)
    nop
    sh $t8, 0x10($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D27C EndDriftMarkDraw
# WHAT IT DOES: Draws the swinging mark that drifts in.
# HOW: Three pictures from 0x19 on, to and fro by a table of four frames.
# Entry: the mark. Exit: nothing.
.section .text.EndDriftMarkDraw, "ax", @progbits
.globl EndDriftMarkDraw
EndDriftMarkDraw:
    addiu $sp, $sp, -0x28
    sw $a0, 0x28($sp)
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x24($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x28($sp)
    lui $a3, %hi(end_drift_mark_frames)
    lhu $t6, 0x1C($v1)
    lh $a0, 0x18($v1)
    sll $t7, $t6, 1
    addu $a3, $a3, $t7
    lhu $a3, %lo(end_drift_mark_frames)($a3)
    lh $a1, 0x1A($v1)
    addiu $a3, $a3, 0x19
    andi $t8, $a3, 0xFFFF
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a3, $t8
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lw $ra, 0x24($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 8003D2F4 EndDriftMarkRun
# WHAT IT DOES: Runs the swinging mark that drifts in.
# HOW: A frame every seventh. A point right every frame up to 18; given
#   back at step 4 of the scene.
# Entry: the mark. Exit: nothing.
.section .text.EndDriftMarkRun, "ax", @progbits
.globl EndDriftMarkRun
EndDriftMarkRun:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x1E($a0)
    li $at, 0x7
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0xFFFF
    move $a2, $a0
    bne $t8, $at, 1f
     sh $t7, 0x1E($a0)
    lhu $t9, 0x1C($a0)
    sh $zero, 0x1E($a0)
    addiu $t0, $t9, 0x1
    andi $t1, $t0, 0x3
    sh $t1, 0x1C($a0)
1:
    lh $v0, 0x18($a2)
    lui $t3, %hi(ending_step)
    slti $at, $v0, 0x12
    beq $at, $zero, 2f
     addiu $t2, $v0, 0x1
    sh $t2, 0x18($a2)
2:
    lhu $t3, %lo(ending_step)($t3)
    li $at, 0x4
    bne $t3, $at, 3f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 4f
     lw $ra, 0x14($sp)
3:
    lui $a1, %hi(EndDriftMarkDraw)
    addiu $a1, $a1, %lo(EndDriftMarkDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003D384 EndDriftMarkInit
# WHAT IT DOES: Starts the swinging mark that drifts in.
# HOW: Left of the screen, at the top.
# Entry: the mark. Exit: nothing.
.section .text.EndDriftMarkInit, "ax", @progbits
.globl EndDriftMarkInit
EndDriftMarkInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0xA7
    li $t7, -0x61
    lui $a1, %hi(EndDriftMarkRun)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $zero, 0x1E($a0)
    sh $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndDriftMarkRun)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
