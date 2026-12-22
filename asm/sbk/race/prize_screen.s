# The end of a race alone against the computer: the place, the prize for it and
# the coins picked up, which run into the player's money while they count
# down. Each part of the screen joins in after 20 frames.

.set noreorder
.set noat
.set nomacro

# @routine 80057E90 PrizeScreenDrawPlace
# WHAT IT DOES: Draws the place the player came in at, and the rider.
# HOW: Four pictures, unless it was the first place. While the screen fades
#   in they are drawn through the fade.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenDrawPlace, "ax", @progbits
.globl PrizeScreenDrawPlace
PrizeScreenDrawPlace:
    lui $t6, %hi(riders+0x509)
    lb $t6, %lo(riders+0x509)($t6)
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    beq $t6, $zero, 2f
     move $a3, $a0
    lh $t7, 0x18($a0)
    li $at, 0xFF
    beq $t7, $at, 1f
     lui $a0, %hi(loaded_blocks+0x3E)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t1, 0xFC11                      # 0xFC119623
    addiu $t0, $v0, 0x8
    sw $t0, 0x0($s0)
    lui $t2, 0xFF2F                      # 0xFF2FFFFF
    ori $t2, $t2, 0xFFFF
    ori $t1, $t1, 0x9623
    sw $t1, 0x0($v0)
    sw $t2, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t4, 0xB900                      # 0xB900031D
    addiu $t3, $v0, 0x8
    sw $t3, 0x0($s0)
    lui $t5, 0x50                        # 0x00504240
    ori $t5, $t5, 0x4240
    ori $t4, $t4, 0x31D
    sw $t4, 0x0($v0)
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t7, 0xFA00                      # 0xFA000000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $t7, 0x0($v0)
    lh $t8, 0x18($a3)
    li $at, -0x100
    andi $t9, $t8, 0xFF
    or $t0, $t9, $at
    sw $t0, 0x4($v0)
1:
    lui $s0, %hi(gfx_next)
    lh $a0, %lo(loaded_blocks+0x3E)($a0)
    addiu $s0, $s0, %lo(gfx_next)
    jal MemoryAddress
     sw $a3, 0x20($sp)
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
    andi $t1, $a3, 0xFFFF
    move $a3, $t1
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
    andi $t2, $a3, 0xFFFF
    move $a3, $t2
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
    andi $t3, $a3, 0xFFFF
    move $a3, $t3
    li $a1, 0x6
    jal SpriteDraw
     move $a2, $v0
    lw $t4, 0x20($sp)
    li $at, 0xFF
    lh $t5, 0x18($t4)
    lui $t7, 0x600                       # 0x06000000
    beq $t5, $at, 2f
     lui $t8, %hi(flat_dl)
    lw $v0, 0x0($s0)
    addiu $t8, $t8, %lo(flat_dl)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $t8, 0x4($v0)
    sw $t7, 0x0($v0)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005804C PrizeScreenDrawPrize
# WHAT IT DOES: Draws the prize that is still to be paid out.
# HOW: Figure by figure, then the picture that follows a sum.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenDrawPrize, "ax", @progbits
.globl PrizeScreenDrawPrize
PrizeScreenDrawPrize:
    addiu $sp, $sp, -0x60
    sw $ra, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    move $a3, $a0
    lh $a2, 0x1C($a3)
    lui $a1, %hi(D_800E1250)
    addiu $a1, $a1, %lo(D_800E1250)
    jal sprintf
     addiu $a0, $sp, 0x38
    lui $s2, %hi(loaded_blocks)
    li $s1, 0x20
    addiu $s2, $s2, %lo(loaded_blocks)
    addiu $s0, $sp, 0x38
    li $s3, 0x20
1:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 3f
     nop
    beq $s3, $v0, 2f
     nop
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t7, $a3, 0xFFFF
    sra $t6, $a0, 16
    move $a0, $t6
    move $a3, $t7
    li $a1, -0x3F
    jal SpriteDraw
     move $a2, $v0
2:
    addiu $s1, $s1, 0x8
    b 1b
     addiu $s0, $s0, 0x1
3:
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t8, $a0, 16
    move $a0, $t8
    li $a1, -0x3F
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 8005812C PrizeScreenDrawCoins
# WHAT IT DOES: Draws the coins that are still to be paid out.
# HOW: As the prize. In last place, where they are not paid, in another colour
#   with a picture over them.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenDrawCoins, "ax", @progbits
.globl PrizeScreenDrawCoins
PrizeScreenDrawCoins:
    addiu $sp, $sp, -0x78
    lui $a2, %hi(riders+0x568)
    sw $ra, 0x34($sp)
    sw $s2, 0x28($sp)
    sw $a0, 0x78($sp)
    lw $a2, %lo(riders+0x568)($a2)
    lui $a1, %hi(D_800E1254)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    move $s2, $zero
    addiu $a1, $a1, %lo(D_800E1254)
    jal sprintf
     addiu $a0, $sp, 0x4C
    lui $t6, %hi(riders+0x509)
    lb $t6, %lo(riders+0x509)($t6)
    li $at, 0x3
    bne $t6, $at, 1f
     li $s1, 0x20
    b 2f
     li $v0, 0xD
1:
    li $v0, 0xC
2:
    addiu $t7, $sp, 0x4C
    addu $s0, $s2, $t7
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    li $s2, 0x20
    andi $s3, $v0, 0xFFFF
3:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 5f
     nop
    beq $s2, $v0, 4f
     nop
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t9, $a3, 0xFFFF
    sra $t8, $a0, 16
    move $a0, $t8
    move $a3, $t9
    sw $s3, 0x10($sp)
    li $a1, -0xF
    jal SpriteDrawRecoloured
     move $a2, $v0
4:
    addiu $s1, $s1, 0x8
    b 3b
     addiu $s0, $s0, 0x1
5:
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t0, $a0, 16
    move $a0, $t0
    li $a1, -0xF
    move $a2, $v0
    li $a3, 0x37
    jal SpriteDrawRecoloured
     sw $s3, 0x10($sp)
    lui $t1, %hi(riders+0x509)
    lb $t1, %lo(riders+0x509)($t1)
    li $at, 0x3
    bne $t1, $at, 6f
     lw $ra, 0x34($sp)
    lh $a0, 0x3E($s4)
    jal MemoryAddress
     nop
    li $a0, 0x18
    li $a1, -0xB
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x4E
    lw $ra, 0x34($sp)
6:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x78

# @routine 8005827C PrizeScreenDrawMoney
# WHAT IT DOES: Draws the player's money.
# HOW: As the prize.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenDrawMoney, "ax", @progbits
.globl PrizeScreenDrawMoney
PrizeScreenDrawMoney:
    addiu $sp, $sp, -0x60
    lui $a2, %hi(riders+0xC)
    sw $ra, 0x24($sp)
    sw $a0, 0x60($sp)
    lw $a2, %lo(riders+0xC)($a2)
    lui $a1, %hi(D_800E1258)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    addiu $a1, $a1, %lo(D_800E1258)
    jal sprintf
     addiu $a0, $sp, 0x38
    lui $s2, %hi(loaded_blocks)
    li $s1, 0x18
    addiu $s2, $s2, %lo(loaded_blocks)
    addiu $s0, $sp, 0x38
    li $s3, 0x20
1:
    lbu $v0, 0x0($s0)
    nop
    beq $v0, $zero, 3f
     nop
    beq $s3, $v0, 2f
     nop
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    addiu $a3, $a3, -0x5
    andi $t7, $a3, 0xFFFF
    sra $t6, $a0, 16
    move $a0, $t6
    move $a3, $t7
    li $a1, 0x21
    jal SpriteDraw
     move $a2, $v0
2:
    addiu $s1, $s1, 0x8
    b 1b
     addiu $s0, $s0, 0x1
3:
    lh $a0, 0x3E($s2)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t8, $a0, 16
    move $a0, $t8
    li $a1, 0x21
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x37
    lw $ra, 0x24($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x60

# @routine 80058360 PrizeScreenDrawHeadings
# WHAT IT DOES: Draws the headings of the three sums.
# HOW: Through the fade while the screen fades in.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenDrawHeadings, "ax", @progbits
.globl PrizeScreenDrawHeadings
PrizeScreenDrawHeadings:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lh $t7, 0x18($a0)
    li $at, 0xFF
    beq $t7, $at, 1f
     li $a0, 0x8
    lui $t0, %hi(gfx_next)
    addiu $t0, $t0, %lo(gfx_next)
    lw $v0, 0x0($t0)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($t0)
    sw $zero, 0x4($v0)
    sw $t9, 0x0($v0)
    lw $v0, 0x0($t0)
    lui $t2, 0xFC11                      # 0xFC119623
    addiu $t1, $v0, 0x8
    sw $t1, 0x0($t0)
    lui $t3, 0xFF2F                      # 0xFF2FFFFF
    ori $t3, $t3, 0xFFFF
    ori $t2, $t2, 0x9623
    sw $t2, 0x0($v0)
    sw $t3, 0x4($v0)
    lw $v0, 0x0($t0)
    lui $t5, 0xB900                      # 0xB900031D
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($t0)
    lui $t6, 0x50                        # 0x00504240
    ori $t6, $t6, 0x4240
    ori $t5, $t5, 0x31D
    sw $t5, 0x0($v0)
    sw $t6, 0x4($v0)
    lw $v0, 0x0($t0)
    lui $t8, 0xFA00                      # 0xFA000000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($t0)
    sw $t8, 0x0($v0)
    lw $t9, 0x18($sp)
    li $at, -0x100
    lh $t1, 0x18($t9)
    nop
    andi $t2, $t1, 0xFF
    or $t3, $t2, $at
    sw $t3, 0x4($v0)
1:
    lui $a2, %hi(D_800E125C)
    addiu $a2, $a2, %lo(D_800E125C)
    li $a1, -0x48
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a2, %hi(D_800E126C)
    addiu $a2, $a2, %lo(D_800E126C)
    move $a0, $zero
    li $a1, -0x18
    jal SmallLettersWrite
     li $a3, 0x5
    lui $a2, %hi(D_800E127C)
    addiu $a2, $a2, %lo(D_800E127C)
    li $a0, 0x4
    li $a1, 0x18
    jal SmallLettersWrite
     li $a3, 0x5
    lw $t4, 0x18($sp)
    lui $t0, %hi(gfx_next)
    lh $t5, 0x18($t4)
    li $at, 0xFF
    beq $t5, $at, 2f
     addiu $t0, $t0, %lo(gfx_next)
    lw $v0, 0x0($t0)
    lui $t8, %hi(flat_dl)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($t0)
    addiu $t8, $t8, %lo(flat_dl)
    lui $t7, 0x600                       # 0x06000000
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800584A0 PrizeScreenEnd
# WHAT IT DOES: Shows the whole prize screen until the race is taken down.
# HOW: Only draws.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenEnd, "ax", @progbits
.globl PrizeScreenEnd
PrizeScreenEnd:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    move $s0, $a0
    sw $ra, 0x1C($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPlace)
    addiu $a1, $a1, %lo(PrizeScreenDrawPlace)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPrize)
    addiu $a1, $a1, %lo(PrizeScreenDrawPrize)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawCoins)
    addiu $a1, $a1, %lo(PrizeScreenDrawCoins)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawMoney)
    addiu $a1, $a1, %lo(PrizeScreenDrawMoney)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(PrizeScreenDrawHeadings)
    addiu $a1, $a1, %lo(PrizeScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058538 PrizeScreenAwaitButton
# WHAT IT DOES: Shows the finished sums until the player presses A.
# HOW: Then sets the flag that ends the results.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenAwaitButton, "ax", @progbits
.globl PrizeScreenAwaitButton
PrizeScreenAwaitButton:
    lui $t6, %hi(buttons_pressed)
    lw $t6, %lo(buttons_pressed)($t6)
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    andi $t7, $t6, 0x8000
    move $s0, $a0
    beq $t7, $zero, 1f
     sw $ra, 0x1C($sp)
    li $a0, 0x18
    jal SoundPlay
     li $a1, 0x32
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t8, 0x0($v0)
    lui $a1, %hi(PrizeScreenEnd)
    ori $t9, $t8, 0x10
    sw $t9, 0x0($v0)
    addiu $a1, $a1, %lo(PrizeScreenEnd)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPlace)
    addiu $a1, $a1, %lo(PrizeScreenDrawPlace)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPrize)
    addiu $a1, $a1, %lo(PrizeScreenDrawPrize)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawCoins)
    addiu $a1, $a1, %lo(PrizeScreenDrawCoins)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawMoney)
    addiu $a1, $a1, %lo(PrizeScreenDrawMoney)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(PrizeScreenDrawHeadings)
    addiu $a1, $a1, %lo(PrizeScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058610 PrizeScreenPay
# WHAT IT DOES: Pays the prize and the coins out into the player's money.
# HOW: 8 of each a frame, all that is left once A is pressed; the coins not
#   in last place. The money stops at 999999. A sound every third frame while
#   either runs, another when both are done.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenPay, "ax", @progbits
.globl PrizeScreenPay
PrizeScreenPay:
    addiu $sp, $sp, -0x28
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $zero, 0x20($sp)
    lh $v1, 0x1C($a0)
    move $s0, $a0
    beq $v1, $zero, 1f
     slti $at, $v1, 0x9
    li $t6, 0x1
    sw $t6, 0x20($sp)
1:
    bne $at, $zero, 2f
     lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    lw $t7, 0xC($v0)
    nop
    addiu $t8, $t7, 0x8
    sw $t8, 0xC($v0)
    lh $t9, 0x1C($s0)
    nop
    addiu $t0, $t9, -0x8
    b 3f
     sh $t0, 0x1C($s0)
2:
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    lw $t1, 0xC($v0)
    lui $at, %hi(riders+0xC)
    addu $t2, $t1, $v1
    sw $t2, %lo(riders+0xC)($at)
    sh $zero, 0x1C($s0)
3:
    lb $t3, 0x509($v0)
    li $a0, 0x3
    beq $a0, $t3, 6f
     lui $t0, %hi(buttons_pressed)
    lw $v1, 0x568($v0)
    li $t4, 0x1
    beq $v1, $zero, 4f
     slti $at, $v1, 0x9
    sw $t4, 0x20($sp)
4:
    bne $at, $zero, 5f
     addiu $t7, $v1, -0x8
    lw $t5, 0xC($v0)
    sw $t7, 0x568($v0)
    addiu $t6, $t5, 0x8
    b 6f
     sw $t6, 0xC($v0)
5:
    lw $t8, 0xC($v0)
    sw $zero, 0x568($v0)
    addu $t9, $t8, $v1
    sw $t9, 0xC($v0)
6:
    lw $t0, %lo(buttons_pressed)($t0)
    nop
    andi $t1, $t0, 0x8000
    beq $t1, $zero, 8f
     nop
    lw $t2, 0xC($v0)
    lh $t3, 0x1C($s0)
    lui $at, %hi(riders+0xC)
    addu $t4, $t2, $t3
    sw $t4, %lo(riders+0xC)($at)
    lb $t5, 0x509($v0)
    nop
    beq $a0, $t5, 7f
     nop
    lw $t6, 0xC($v0)
    lw $t7, 0x568($v0)
    sw $zero, 0x568($v0)
    addu $t8, $t6, $t7
    sw $t8, 0xC($v0)
7:
    sh $zero, 0x1C($s0)
8:
    lw $t9, 0xC($v0)
    lui $at, 0xF                         # 0x000F4240
    ori $at, $at, 0x4240
    slt $at, $t9, $at
    bne $at, $zero, 9f
     lui $t0, 0xF                         # 0x000F423F
    ori $t0, $t0, 0x423F
    sw $t0, 0xC($v0)
9:
    lb $t1, 0x509($v0)
    nop
    beq $a0, $t1, 10f
     nop
    lh $t2, 0x1C($s0)
    nop
    bne $t2, $zero, 12f
     lw $t5, 0x20($sp)
    lw $t3, 0x568($v0)
    li $a0, 0x2
    bne $t3, $zero, 12f
     lw $t5, 0x20($sp)
    jal SoundPlay
     li $a1, 0x32
    lui $a1, %hi(PrizeScreenAwaitButton)
    addiu $a1, $a1, %lo(PrizeScreenAwaitButton)
    jal ObjectSetUpdate
     move $a0, $s0
    b 12f
     lw $t5, 0x20($sp)
10:
    lh $t4, 0x1C($s0)
    li $a0, 0x2
    bne $t4, $zero, 11f
     li $a1, 0x32
    jal SoundPlay
     sw $zero, 0x20($sp)
    lui $a1, %hi(PrizeScreenAwaitButton)
    addiu $a1, $a1, %lo(PrizeScreenAwaitButton)
    jal ObjectSetUpdate
     move $a0, $s0
11:
    lw $t5, 0x20($sp)
12:
    nop
    beq $t5, $zero, 14f
     nop
    lh $v0, 0x1A($s0)
    li $t6, 0x2
    bne $v0, $zero, 13f
     addiu $t7, $v0, -0x1
    sh $t6, 0x1A($s0)
    li $a0, 0x1A
    jal SoundPlay
     li $a1, 0x32
    b 14f
     nop
13:
    sh $t7, 0x1A($s0)
14:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPlace)
    addiu $a1, $a1, %lo(PrizeScreenDrawPlace)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPrize)
    addiu $a1, $a1, %lo(PrizeScreenDrawPrize)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawCoins)
    addiu $a1, $a1, %lo(PrizeScreenDrawCoins)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawMoney)
    addiu $a1, $a1, %lo(PrizeScreenDrawMoney)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(PrizeScreenDrawHeadings)
    addiu $a1, $a1, %lo(PrizeScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80058880 PrizeScreenShowMoney
# WHAT IT DOES: Shows all sums, then starts to pay out.
# HOW: 20 frames.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenShowMoney, "ax", @progbits
.globl PrizeScreenShowMoney
PrizeScreenShowMoney:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1A($a0)
    lui $a1, %hi(PrizeScreenPay)
    addiu $t7, $t6, -0x1
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    move $s0, $a0
    bne $t8, $zero, 1f
     addiu $a1, $a1, %lo(PrizeScreenPay)
    jal ObjectSetUpdate
     sh $zero, 0x1A($a0)
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPlace)
    addiu $a1, $a1, %lo(PrizeScreenDrawPlace)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPrize)
    addiu $a1, $a1, %lo(PrizeScreenDrawPrize)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawCoins)
    addiu $a1, $a1, %lo(PrizeScreenDrawCoins)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawMoney)
    addiu $a1, $a1, %lo(PrizeScreenDrawMoney)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(PrizeScreenDrawHeadings)
    addiu $a1, $a1, %lo(PrizeScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8005893C PrizeScreenShowCoins
# WHAT IT DOES: Shows prize and coins, then the money too.
# HOW: 20 frames, and a sound for the change.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenShowCoins, "ax", @progbits
.globl PrizeScreenShowCoins
PrizeScreenShowCoins:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1A($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    li $t9, 0x14
    bne $t8, $zero, 1f
     li $a1, 0x32
    sh $t9, 0x1A($a0)
    jal SoundPlay
     li $a0, 0x1A
    lui $a1, %hi(PrizeScreenShowMoney)
    addiu $a1, $a1, %lo(PrizeScreenShowMoney)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPlace)
    addiu $a1, $a1, %lo(PrizeScreenDrawPlace)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPrize)
    addiu $a1, $a1, %lo(PrizeScreenDrawPrize)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawCoins)
    addiu $a1, $a1, %lo(PrizeScreenDrawCoins)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(PrizeScreenDrawHeadings)
    addiu $a1, $a1, %lo(PrizeScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800589F4 PrizeScreenShowPrize
# WHAT IT DOES: Shows the prize, then the coins too.
# HOW: 20 frames, and a sound for the change.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenShowPrize, "ax", @progbits
.globl PrizeScreenShowPrize
PrizeScreenShowPrize:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1A($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    li $a0, 0x1A
    bne $t8, $zero, 1f
     nop
    jal SoundPlay
     li $a1, 0x32
    li $t9, 0x14
    lui $a1, %hi(PrizeScreenShowCoins)
    sh $t9, 0x1A($s0)
    addiu $a1, $a1, %lo(PrizeScreenShowCoins)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPlace)
    addiu $a1, $a1, %lo(PrizeScreenDrawPlace)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPrize)
    addiu $a1, $a1, %lo(PrizeScreenDrawPrize)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(PrizeScreenDrawHeadings)
    addiu $a1, $a1, %lo(PrizeScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058A98 PrizeScreenShowPlace
# WHAT IT DOES: Shows place and headings, then the prize too.
# HOW: 20 frames, and a sound for the change.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenShowPlace, "ax", @progbits
.globl PrizeScreenShowPlace
PrizeScreenShowPlace:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t6, 0x1A($a0)
    move $s0, $a0
    addiu $t7, $t6, -0x1
    sh $t7, 0x1A($a0)
    lh $t8, 0x1A($a0)
    li $t9, 0x14
    bne $t8, $zero, 1f
     li $a1, 0x32
    sh $t9, 0x1A($a0)
    jal SoundPlay
     li $a0, 0x1A
    lui $a1, %hi(PrizeScreenShowPrize)
    addiu $a1, $a1, %lo(PrizeScreenShowPrize)
    jal ObjectSetUpdate
     move $a0, $s0
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPlace)
    addiu $a1, $a1, %lo(PrizeScreenDrawPlace)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $s0
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(PrizeScreenDrawHeadings)
    addiu $a1, $a1, %lo(PrizeScreenDrawHeadings)
    addiu $a0, $a0, %lo(front_text_list)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80058B20 PrizeScreenFadeIn
# WHAT IT DOES: Fades place and headings in.
# HOW: 16 steps.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenFadeIn, "ax", @progbits
.globl PrizeScreenFadeIn
PrizeScreenFadeIn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x18($a0)
    move $a2, $a0
    addiu $t7, $t6, 0x10
    sh $t7, 0x18($a0)
    lh $t8, 0x18($a0)
    li $t9, 0x14
    slti $at, $t8, 0x100
    bne $at, $zero, 1f
     li $t0, 0xFF
    sh $t9, 0x1A($a0)
    sh $t0, 0x18($a0)
    lui $a1, %hi(PrizeScreenShowPlace)
    addiu $a1, $a1, %lo(PrizeScreenShowPlace)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(PrizeScreenDrawPlace)
    addiu $a1, $a1, %lo(PrizeScreenDrawPlace)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    lui $a0, %hi(front_text_list)
    lui $a1, %hi(PrizeScreenDrawHeadings)
    addiu $a1, $a1, %lo(PrizeScreenDrawHeadings)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_text_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80058BAC PrizeScreenInit
# WHAT IT DOES: Sets up the prize screen.
# HOW: Looks the prize up by course and place.
# Entry: the object. Exit: nothing.
.section .text.PrizeScreenInit, "ax", @progbits
.globl PrizeScreenInit
PrizeScreenInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sh $zero, 0x18($a0)
    lui $t6, %hi(riders+0x509)
    lui $t8, %hi(course)
    lh $t9, %lo(course)($t8)
    lb $t6, %lo(riders+0x509)($t6)
    sll $t0, $t9, 3
    sll $t7, $t6, 1
    addu $t1, $t7, $t0
    lui $t2, %hi(race_prizes)
    addu $t2, $t2, $t1
    lh $t2, %lo(race_prizes)($t2)
    lui $a1, %hi(PrizeScreenFadeIn)
    addiu $a1, $a1, %lo(PrizeScreenFadeIn)
    jal ObjectSetUpdate
     sh $t2, 0x1C($a0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
