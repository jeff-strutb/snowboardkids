# The banner that slides in with the coins a rider has just been given.

.set noreorder
.set noat
.set nomacro

# @routine 80060D10 CoinsBannerDraw
# WHAT IT DOES: Draws the banner in its rider's view.
# HOW: The plate, four digits 8 apart with blanks left out, and the sign after
#   them. A digit's picture is its character less 5.
# Entry: the banner. Exit: nothing.
.section .text.CoinsBannerDraw, "ax", @progbits
.globl CoinsBannerDraw
CoinsBannerDraw:
    addiu $sp, $sp, -0x70
    sw $ra, 0x34($sp)
    sw $s5, 0x30($sp)
    sw $s4, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s2, 0x24($sp)
    sw $s1, 0x20($sp)
    sw $s0, 0x1C($sp)
    lui $t7, %hi(view_number)
    lbu $t7, %lo(view_number)($t7)
    lb $t6, 0x30($a0)
    move $s2, $a0
    bne $t6, $t7, 3f
     lui $s5, %hi(loaded_blocks)
    addiu $s5, $s5, %lo(loaded_blocks)
    lh $a0, 0x3E($s5)
    jal MemoryAddress
     nop
    lw $a0, 0x1C($s2)
    lw $a1, 0x20($s2)
    addiu $a0, $a0, -0x34
    addiu $a1, $a1, -0x8
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x8B
    lui $a1, %hi(D_800E14D0)
    lw $a2, 0x2C($s2)
    addiu $a1, $a1, %lo(D_800E14D0)
    jal sprintf
     addiu $a0, $sp, 0x48
    addiu $s1, $sp, 0x48
    move $s0, $zero
    li $s4, 0x20
    li $s3, 0x20
1:
    lbu $t2, 0x0($s1)
    nop
    beq $s3, $t2, 2f
     nop
    lh $a0, 0x3E($s5)
    jal MemoryAddress
     nop
    lw $t3, 0x1C($s2)
    lw $a1, 0x20($s2)
    lbu $a3, 0x0($s1)
    addu $a0, $t3, $s0
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, -0x8
    addiu $a3, $a3, -0x5
    andi $t8, $a3, 0xFFFF
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    li $t9, 0xE
    sw $t9, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    move $a3, $t8
    jal SpriteDrawRecoloured
     move $a2, $v0
2:
    addiu $s0, $s0, 0x8
    bne $s0, $s4, 1b
     addiu $s1, $s1, 0x1
    lh $a0, 0x3E($s5)
    jal MemoryAddress
     nop
    lw $t0, 0x1C($s2)
    lw $a1, 0x20($s2)
    addu $a0, $t0, $s0
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, -0x8
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    li $t5, 0xE
    sw $t5, 0x10($sp)
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    move $a2, $v0
    jal SpriteDrawRecoloured
     li $a3, 0x37
3:
    lw $ra, 0x34($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    lw $s4, 0x2C($sp)
    lw $s5, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 80060E7C CoinsBannerSlideOut
# WHAT IT DOES: Slides the banner out to the right, then is done.
# HOW: Four faster each frame, until the step is 56.
# Entry: the banner. Exit: nothing.
.section .text.CoinsBannerSlideOut, "ax", @progbits
.globl CoinsBannerSlideOut
CoinsBannerSlideOut:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    li $at, 0x38
    addiu $t8, $v0, 0x4
    addu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x1C($a0)
    bne $t8, $at, 1f
     sw $t8, 0x28($a0)
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(CoinsBannerDraw)
    addiu $a1, $a1, %lo(CoinsBannerDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80060EDC CoinsBannerStand
# WHAT IT DOES: Lets the banner stand.
# HOW: Counts wait down, then slides it out.
# Entry: the banner. Exit: nothing.
.section .text.CoinsBannerStand, "ax", @progbits
.globl CoinsBannerStand
CoinsBannerStand:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x18($a0)
    move $a2, $a0
    addiu $t7, $t6, -0x1
    andi $t8, $t7, 0xFFFF
    bne $t8, $zero, 1f
     sh $t7, 0x18($a0)
    lui $a1, %hi(CoinsBannerSlideOut)
    addiu $a1, $a1, %lo(CoinsBannerSlideOut)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(CoinsBannerDraw)
    addiu $a1, $a1, %lo(CoinsBannerDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80060F38 CoinsBannerSlideIn
# WHAT IT DOES: Slides the banner in from the right.
# HOW: Four slower each frame; at rest it stands for 45 frames.
# Entry: the banner. Exit: nothing.
.section .text.CoinsBannerSlideIn, "ax", @progbits
.globl CoinsBannerSlideIn
CoinsBannerSlideIn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x28($a0)
    lw $t6, 0x1C($a0)
    addiu $t8, $v0, -0x4
    subu $t7, $t6, $v0
    move $a2, $a0
    sw $t7, 0x1C($a0)
    bne $t8, $zero, 1f
     sw $t8, 0x28($a0)
    li $t0, 0x2D
    sh $t0, 0x18($a0)
    lui $a1, %hi(CoinsBannerStand)
    addiu $a1, $a1, %lo(CoinsBannerStand)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(CoinsBannerDraw)
    addiu $a1, $a1, %lo(CoinsBannerDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80060FA4 CoinsBannerInit
# WHAT IT DOES: Sets the banner up, if its rider has a view of his own.
# HOW: Off to the right; higher up when there are two views.
# Entry: the banner. Exit: nothing.
.section .text.CoinsBannerInit, "ax", @progbits
.globl CoinsBannerInit
CoinsBannerInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lb $t6, 0x30($a0)
    lui $t8, %hi(views)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 4
    addu $t8, $t8, $t7
    lb $t8, %lo(views)($t8)
    lui $t9, %hi(player_count)
    beq $t8, $zero, 3f
     li $t2, 0x38
    lbu $t9, %lo(player_count)($t9)
    li $at, 0x1
    bne $t9, $at, 1f
     li $t3, 0x1A4
    li $t0, -0x24
    b 2f
     sw $t0, 0x20($a0)
1:
    li $t1, -0x16
    sw $t1, 0x20($a0)
2:
    lui $a1, %hi(CoinsBannerSlideIn)
    sw $t2, 0x28($a0)
    sw $t3, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CoinsBannerSlideIn)
    b 4f
     lw $ra, 0x14($sp)
3:
    jal ObjectFree
     nop
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80061034 CoinsBannerMake
# WHAT IT DOES: Shows a rider how many coins he got.
# HOW: Makes the banner, priority 0x64.
# Entry: the coins, the rider's number. Exit: nothing.
.section .text.CoinsBannerMake, "ax", @progbits
.globl CoinsBannerMake
CoinsBannerMake:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    lui $a0, %hi(CoinsBannerInit)
    addiu $a0, $a0, %lo(CoinsBannerInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    beq $v0, $zero, 1f
     lw $ra, 0x14($sp)
    lw $t6, 0x18($sp)
    nop
    sw $t6, 0x2C($v0)
    lh $t7, 0x1E($sp)
    nop
    sb $t7, 0x30($v0)
    lw $ra, 0x14($sp)
1:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
