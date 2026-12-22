# The main menu's board: the panel the text about a mode is written on.

.set noreorder
.set noat
.set nomacro

# @routine 8001958C ModeBoardDraw
# WHAT IT DOES: Draws the board under the main menu's text.
# HOW: Four sprites, 0x40 apart.
# Entry: the board. Exit: nothing.
.section .text.ModeBoardDraw, "ax", @progbits
.globl ModeBoardDraw
ModeBoardDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    move $s0, $a0
    lui $a0, %hi(menu_sprites_block)
    sw $ra, 0x2C($sp)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    sll $t8, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x4
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a1, 0x1A($s0)
    lh $a0, 0x18($s0)
    addiu $a1, $a1, 0x40
    sll $t2, $a1, 16
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x5
    lui $a0, %hi(menu_sprites_block)
    lh $a0, %lo(menu_sprites_block)($a0)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x40
    addiu $a1, $a1, 0x40
    sll $t8, $a1, 16
    sll $t6, $a0, 16
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t8, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x6
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800196CC ModeBoardUpdate
# WHAT IT DOES: Slides the main menu's board in from the left, and out again
#   when a mode has been chosen.
# HOW: 0x20 a frame both ways.
# Entry: the board. Exit: nothing; it frees itself when it is gone.
.section .text.ModeBoardUpdate, "ax", @progbits
.globl ModeBoardUpdate
ModeBoardUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x1C($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     move $v0, $v1
    li $a0, 0x1
    beq $v1, $a0, 3f
     lui $t1, %hi(riders+0x8)
    li $at, 0x2
    beq $v0, $at, 4f
     li $at, 0x3
    beq $v0, $at, 7f
     li $at, 0x3
    b 7f
     li $at, 0x3
1:
    lh $t6, 0x18($a2)
    li $t9, -0x88
    addiu $t7, $t6, 0x20
    sh $t7, 0x18($a2)
    lh $t8, 0x18($a2)
    li $t0, 0x1
    slti $at, $t8, -0x88
    bne $at, $zero, 2f
     nop
    sh $t9, 0x18($a2)
    sb $t0, 0x1C($a2)
2:
    lbu $v1, 0x1C($a2)
    b 7f
     li $at, 0x3
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $t2, 0x2
    bne $a0, $t1, 7f
     li $at, 0x3
    sb $t2, 0x1C($a2)
    b 6f
     andi $v1, $t2, 0xFF
4:
    lh $t3, 0x18($a2)
    li $t6, 0x3
    addiu $t4, $t3, -0x20
    sh $t4, 0x18($a2)
    lh $t5, 0x18($a2)
    nop
    slti $at, $t5, -0x10D
    beq $at, $zero, 5f
     nop
    sb $t6, 0x1C($a2)
5:
    lbu $v1, 0x1C($a2)
    nop
6:
    li $at, 0x3
7:
    bne $v1, $at, 8f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 9f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(ModeBoardDraw)
    addiu $a1, $a1, %lo(ModeBoardDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
9:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800197CC ModeBoardInit
# WHAT IT DOES: Sets up the main menu's board, left of the screen.
# HOW: Its place; the state is 0 already in a new object.
# Entry: the board. Exit: nothing.
.section .text.ModeBoardInit, "ax", @progbits
.globl ModeBoardInit
ModeBoardInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x108
    li $t7, 0x8
    lui $a1, %hi(ModeBoardUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModeBoardUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
