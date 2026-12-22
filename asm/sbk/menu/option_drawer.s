# The small drawer that opens under a menu's entry, with two lines to choose
# from.

.set noreorder
.set noat
.set nomacro

# @routine 800224A0 OptionDrawerDraw
# WHAT IT DOES: Draws the drawer's two lines, the chosen one full, the other
#   half seen, and the glowing frame on the chosen one.
# HOW: menu_question_step[0] holds the drawer's step; while it is open its lowest bit is the
#   line. The object is freed here once the drawer has shut.
# Entry: the drawer. Exit: nothing.
.section .text.OptionDrawerDraw, "ax", @progbits
.globl OptionDrawerDraw
OptionDrawerDraw:
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    addiu $sp, $sp, -0x48
    sw $s0, 0x30($sp)
    move $s0, $a0
    beq $v0, $zero, 6f
     sw $ra, 0x34($sp)
    andi $t6, $v0, 0x1
    bne $t6, $zero, 1f
     lui $a0, %hi(loaded_blocks+0x48)
    b 2f
     li $v1, 0x100
1:
    li $v1, 0x60
2:
    lh $a0, %lo(loaded_blocks+0x48)($a0)
    jal MemoryAddress
     sh $v1, 0x3E($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1C($s0)
    lhu $v1, 0x3E($sp)
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x18
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lhu $v1, 0x3E($sp)
    li $at, 0x100
    bne $v1, $at, 3f
     lui $a0, %hi(loaded_blocks+0x48)
    b 4f
     li $v1, 0x60
3:
    li $v1, 0x100
4:
    lh $a0, %lo(loaded_blocks+0x48)($a0)
    jal MemoryAddress
     sh $v1, 0x3E($sp)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    lhu $v1, 0x3E($sp)
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    li $a3, 0x17
    jal SheetSpriteDrawLit
     sw $v1, 0x1C($sp)
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    li $at, 0x3
    beq $v0, $at, 5f
     lui $a0, %hi(loaded_blocks+0x48)
    li $at, 0x4
    bne $v0, $at, 7f
     slti $at, $v0, 0x5
5:
    lh $a0, %lo(loaded_blocks+0x48)($a0)
    jal MemoryAddress
     nop
    lh $t3, 0x1A($s0)
    lui $t1, %hi(menu_question_step)
    lh $t1, %lo(menu_question_step)($t1)
    lh $a0, 0x18($s0)
    li $t6, 0x20
    li $t7, 0x20
    sll $t2, $t1, 4
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a1, $t2, $t3
    lhu $t8, 0x20($s0)
    addiu $a1, $a1, -0x30
    sll $t4, $a1, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lui $v0, %hi(menu_question_step)
    lh $v0, %lo(menu_question_step)($v0)
    nop
6:
    slti $at, $v0, 0x5
7:
    bne $at, $zero, 8f
     lw $ra, 0x34($sp)
    lh $t9, 0x1E($s0)
    nop
    bne $t9, $zero, 8f
     lw $ra, 0x34($sp)
    jal ObjectFree
     move $a0, $s0
    lw $ra, 0x34($sp)
8:
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8002262C OptionDrawerUpdate
# WHAT IT DOES: Opens and closes the drawer and makes its frame glow.
# HOW: It moves 8 a frame over 0x20; the upper line sets off after the lower one
#   and stops with it. At 0x20 the step goes on by two, to the first line.
# Entry: the drawer. Exit: nothing; menu_question_step[0] is set when it is open.
.section .text.OptionDrawerUpdate, "ax", @progbits
.globl OptionDrawerUpdate
OptionDrawerUpdate:
    lui $a1, %hi(menu_question_step)
    addiu $a1, $a1, %lo(menu_question_step)
    lh $v0, 0x0($a1)
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    beq $v0, $zero, 6f
     move $a2, $a0
    li $at, 0x3
    beq $v0, $at, 6f
     li $at, 0x4
    beq $v0, $at, 6f
     slti $at, $v0, 0x5
    beq $at, $zero, 1f
     li $v1, -0x1
    b 1f
     li $v1, 0x1
1:
    lh $t6, 0x1E($a2)
    sll $a0, $v1, 3
    addu $t7, $t6, $a0
    sh $t7, 0x1E($a2)
    lh $v0, 0x1E($a2)
    li $at, 0x20
    bne $v0, $at, 2f
     li $at, 0x8
    lh $t8, 0x0($a1)
    li $t0, 0x100
    addiu $t9, $t8, 0x2
    sh $t9, 0x0($a1)
    lh $v0, 0x1E($a2)
    sh $zero, 0x22($a2)
    sh $t0, 0x20($a2)
    li $at, 0x8
2:
    bne $a0, $at, 4f
     slti $at, $v0, 0x18
    beq $at, $zero, 3f
     nop
    lh $t1, 0x1A($a2)
    nop
    addiu $t2, $t1, 0x8
    sh $t2, 0x1A($a2)
3:
    lh $t3, 0x1C($a2)
    lui $v0, %hi(menu_question_step)
    addiu $t4, $t3, 0x8
    sh $t4, 0x1C($a2)
    lh $v0, %lo(menu_question_step)($v0)
    b 7f
     li $at, 0x3
4:
    slti $at, $v0, 0x10
    beq $at, $zero, 5f
     nop
    lh $t5, 0x1A($a2)
    nop
    addiu $t6, $t5, -0x8
    sh $t6, 0x1A($a2)
5:
    lh $t7, 0x1C($a2)
    lui $v0, %hi(menu_question_step)
    addiu $t8, $t7, -0x8
    sh $t8, 0x1C($a2)
    lh $v0, %lo(menu_question_step)($v0)
    nop
6:
    li $at, 0x3
7:
    beq $v0, $at, 8f
     lui $a0, %hi(front_draw_list)
    li $at, 0x4
    bne $v0, $at, 11f
     nop
8:
    lhu $t9, 0x22($a2)
    nop
    slti $at, $t9, 0x10
    beq $at, $zero, 9f
     nop
    lhu $t0, 0x20($a2)
    nop
    addiu $t1, $t0, -0x9
    b 10f
     sh $t1, 0x20($a2)
9:
    lhu $t2, 0x20($a2)
    nop
    addiu $t3, $t2, 0x9
    sh $t3, 0x20($a2)
10:
    lhu $t4, 0x22($a2)
    nop
    addiu $t5, $t4, 0x1
    andi $t6, $t5, 0x1F
    sh $t6, 0x22($a2)
11:
    lui $a1, %hi(OptionDrawerDraw)
    addiu $a1, $a1, %lo(OptionDrawerDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800227A0 OptionDrawerInit
# WHAT IT DOES: Starts the drawer, shut.
# HOW: Both lines lie at one height.
# Entry: the object. Exit: nothing.
.section .text.OptionDrawerInit, "ax", @progbits
.globl OptionDrawerInit
OptionDrawerInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $v0, 0x2F
    li $t6, -0x74
    lui $a1, %hi(OptionDrawerUpdate)
    sh $t6, 0x18($a0)
    sh $v0, 0x1A($a0)
    sh $v0, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(OptionDrawerUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
