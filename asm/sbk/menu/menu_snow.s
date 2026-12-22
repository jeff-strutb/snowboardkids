# The large snowflakes that fall behind the menus.

.set noreorder
.set noat
.set nomacro

# @routine 80053660 MenuSnowDraw
# WHAT IT DOES: Draws a snowflake, in its own view only.
# HOW: One of four images, scaled to its size, in one of five palettes.
# Entry: the flake. Exit: nothing.
.section .text.MenuSnowDraw, "ax", @progbits
.globl MenuSnowDraw
MenuSnowDraw:
    addiu $sp, $sp, -0x30
    sw $ra, 0x2C($sp)
    sw $s0, 0x28($sp)
    lui $t7, %hi(view_number)
    lbu $t7, %lo(view_number)($t7)
    lhu $t6, 0x10($a0)
    move $s0, $a0
    bne $t6, $t7, 1f
     lui $a0, %hi(loaded_blocks+0x54)
    lh $a0, %lo(loaded_blocks+0x54)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lh $a3, 0x1C($s0)
    lhu $v1, 0x28($s0)
    sw $zero, 0x18($sp)
    sw $v1, 0x10($sp)
    sw $v1, 0x14($sp)
    lh $t5, 0x2A($s0)
    sra $t8, $a0, 4
    sra $t1, $a1, 4
    addiu $a3, $a3, 0x2
    andi $t4, $a3, 0xFFFF
    sll $t2, $t1, 16
    sll $t9, $t8, 16
    addiu $t6, $t5, 0x2
    sw $t6, 0x1C($sp)
    sra $a0, $t9, 16
    sra $a1, $t2, 16
    move $a3, $t4
    jal SheetSpriteDraw
     move $a2, $v0
1:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800536F4 MenuSnowDrift
# WHAT IT DOES: Runs a flake that drifts from side to side at random, until it
#   is below the screen.
# HOW: It speeds up one way for a random time, then slows until it stands, and
#   goes the other way.
# Entry: the flake. Exit: nothing.
.section .text.MenuSnowDrift, "ax", @progbits
.globl MenuSnowDrift
MenuSnowDrift:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x1C($a0)
    lh $t9, 0x24($a0)
    addiu $t7, $t6, 0x1
    andi $t8, $t7, 0x3
    move $a2, $a0
    bltz $t9, 2f
     sh $t8, 0x1C($a0)
    lh $v0, 0x26($a0)
    nop
    beq $v0, $zero, 1f
     nop
    lh $t0, 0x20($a0)
    addiu $t2, $v0, -0x1
    addiu $t1, $t0, 0x4
    sh $t1, 0x20($a0)
    lh $v1, 0x20($a0)
    b 4f
     sh $t2, 0x26($a0)
1:
    lh $t3, 0x20($a2)
    nop
    addiu $t4, $t3, -0x4
    sh $t4, 0x20($a2)
    lh $v1, 0x20($a2)
    nop
    bne $v1, $zero, 4f
     nop
    jal RandomDraw
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    andi $t5, $v0, 0x1F
    addiu $t6, $t5, 0x10
    li $t7, -0x1
    lh $v1, 0x20($a2)
    sh $t6, 0x26($a2)
    b 4f
     sh $t7, 0x24($a2)
2:
    lh $v0, 0x26($a2)
    nop
    beq $v0, $zero, 3f
     nop
    lh $t8, 0x20($a2)
    addiu $t0, $v0, -0x1
    addiu $t9, $t8, -0x4
    sh $t9, 0x20($a2)
    lh $v1, 0x20($a2)
    b 4f
     sh $t0, 0x26($a2)
3:
    lh $t1, 0x20($a2)
    nop
    addiu $t2, $t1, 0x4
    sh $t2, 0x20($a2)
    lh $v1, 0x20($a2)
    nop
    bne $v1, $zero, 4f
     nop
    jal RandomDraw
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    andi $t3, $v0, 0x1F
    addiu $t4, $t3, 0x10
    li $t5, 0x1
    lh $v1, 0x20($a2)
    sh $t4, 0x26($a2)
    sh $t5, 0x24($a2)
4:
    lh $t8, 0x1A($a2)
    lh $t9, 0x22($a2)
    lh $t6, 0x18($a2)
    addu $t0, $t8, $t9
    sh $t0, 0x1A($a2)
    lh $t1, 0x1A($a2)
    addu $t7, $t6, $v1
    slti $at, $t1, 0x6E1
    bne $at, $zero, 5f
     sh $t7, 0x18($a2)
    jal ObjectFree
     move $a0, $a2
    b 6f
     lw $ra, 0x14($sp)
5:
    lui $a0, %hi(view_front_draw_list)
    lui $a1, %hi(MenuSnowDraw)
    addiu $a1, $a1, %lo(MenuSnowDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(view_front_draw_list)
    lw $ra, 0x14($sp)
6:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80053858 MenuSnowSwing
# WHAT IT DOES: Runs a flake that swings evenly, until it is below the screen.
# HOW: Its sideways speed is a sine. Each time the sine is 0 it gets another
#   width by chance.
# Entry: the flake. Exit: nothing.
.section .text.MenuSnowSwing, "ax", @progbits
.globl MenuSnowSwing
MenuSnowSwing:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $t6, 0x1C($a0)
    lh $t2, 0x24($a0)
    lh $t9, 0x1A($a0)
    lh $t0, 0x22($a0)
    addiu $t7, $t6, 0x1
    addiu $t3, $t2, 0x20
    andi $t8, $t7, 0x3
    andi $t4, $t3, 0xFFF
    addu $t1, $t9, $t0
    move $a2, $a0
    sh $t8, 0x1C($a0)
    sh $t1, 0x1A($a0)
    sh $t4, 0x24($a0)
    lh $a0, 0x24($a0)
    jal Sine
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
    lh $t6, 0x1E($a2)
    lh $t5, 0x18($a2)
    addiu $t7, $t6, 0x30
    multu $v0, $t7
    lh $v1, 0x24($a2)
    mflo $t8
    bgez $t8, 1f
     sra $t9, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t9, $at, 12
1:
    addu $t0, $t5, $t9
    beq $v1, $zero, 2f
     sh $t0, 0x18($a2)
    li $at, 0x800
    bne $v1, $at, 3f
     nop
2:
    jal RandomDraw
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    andi $t1, $v0, 0xF
    sh $t1, 0x1E($a2)
3:
    lh $t2, 0x1A($a2)
    lui $a0, %hi(view_front_draw_list)
    slti $at, $t2, 0x6E1
    bne $at, $zero, 4f
     addiu $a0, $a0, %lo(view_front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 5f
     lw $ra, 0x14($sp)
4:
    lui $a1, %hi(MenuSnowDraw)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(MenuSnowDraw)
    lw $ra, 0x14($sp)
5:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005393C MenuSnowInit
# WHAT IT DOES: Starts a flake above the screen, of one kind or the other.
# HOW: Place, size, speed and palette come by chance; large ones fall faster.
#   Of the drifting kind none ever starts speeding to the right: its way is 0
#   or -1, so the test for more than 0 always fails.
# Entry: the flake. Exit: nothing.
.section .text.MenuSnowInit, "ax", @progbits
.globl MenuSnowInit
MenuSnowInit:
    addiu $sp, $sp, -0x20
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    jal RandomDraw
     move $s0, $a0
    andi $v1, $v0, 0x1
    beq $v1, $zero, 1f
     li $at, 0x1
    beq $v1, $at, 4f
     nop
    b 9f
     lw $ra, 0x1C($sp)
1:
    jal RandomDraw
     nop
    addiu $t6, $v0, -0x80
    sll $t7, $t6, 4
    li $t8, -0x780
    sh $t7, 0x18($s0)
    jal RandomDraw
     sh $t8, 0x1A($s0)
    andi $t9, $v0, 0xF
    jal RandomDraw
     sh $t9, 0x1E($s0)
    sll $t2, $v0, 4
    jal RandomDraw
     sh $t2, 0x24($s0)
    andi $t3, $v0, 0x1
    beq $t3, $zero, 2f
     li $t7, 0x1B
    li $t4, 0x20
    jal RandomDraw
     sh $t4, 0x28($s0)
    andi $t5, $v0, 0x7
    addiu $t6, $t5, 0x40
    b 3f
     sh $t6, 0x22($s0)
2:
    jal RandomDraw
     sh $t7, 0x28($s0)
    andi $t8, $v0, 0x7
    addiu $t9, $t8, 0x20
    sh $t9, 0x22($s0)
3:
    jal RandomDraw
     nop
    li $at, 0x5
    div $zero, $v0, $at
    lui $a1, %hi(MenuSnowSwing)
    addiu $a1, $a1, %lo(MenuSnowSwing)
    move $a0, $s0
    mfhi $t0
    sh $t0, 0x2A($s0)
    jal ObjectSetUpdate
     nop
    b 9f
     lw $ra, 0x1C($sp)
4:
    jal RandomDraw
     nop
    addiu $t1, $v0, -0x80
    sll $t2, $t1, 4
    li $t3, -0x780
    sh $t2, 0x18($s0)
    jal RandomDraw
     sh $t3, 0x1A($s0)
    andi $t4, $v0, 0x1F
    addiu $t5, $t4, -0xF
    jal RandomDraw
     sh $t5, 0x1E($s0)
    sll $t8, $v0, 4
    jal RandomDraw
     sh $t8, 0x24($s0)
    andi $t9, $v0, 0x1
    beq $t9, $zero, 5f
     li $t3, 0x1B
    li $t0, 0x20
    jal RandomDraw
     sh $t0, 0x28($s0)
    andi $t1, $v0, 0x7
    addiu $t2, $t1, 0x3C
    b 6f
     sh $t2, 0x22($s0)
5:
    jal RandomDraw
     sh $t3, 0x28($s0)
    andi $t4, $v0, 0x7
    addiu $t5, $t4, 0x22
    sh $t5, 0x22($s0)
6:
    jal RandomDraw
     nop
    li $at, 0x5
    div $zero, $v0, $at
    mfhi $t6
    sh $t6, 0x2A($s0)
    jal RandomDraw
     nop
    andi $t7, $v0, 0x1
    addiu $t8, $t7, -0x1
    sh $t8, 0x24($s0)
    lh $t9, 0x24($s0)
    nop
    blez $t9, 7f
     nop
    jal RandomDraw
     nop
    sll $t0, $v0, 3
    andi $t1, $t0, 0xF
    b 8f
     sh $t1, 0x20($s0)
7:
    jal RandomDraw
     nop
    subu $at, $zero, $v0
    sll $t2, $at, 3
    andi $t3, $t2, 0xF
    sh $t3, 0x20($s0)
8:
    jal RandomDraw
     nop
    andi $t4, $v0, 0xF
    lui $a1, %hi(MenuSnowDrift)
    sh $t4, 0x26($s0)
    addiu $a1, $a1, %lo(MenuSnowDrift)
    jal ObjectSetUpdate
     move $a0, $s0
    lw $ra, 0x1C($sp)
9:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
