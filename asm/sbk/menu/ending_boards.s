# The snowboards of the ending: two that glide in beside the third and the
# fourth rider, fly off spinning, and lie where they fell until the scene is
# done with them.

.set noreorder
.set noat
.set nomacro

# @routine 8003B308 EndBoardMake
# WHAT IT DOES: Makes one of the ending's boards.
# HOW: Sets its place, a quarter turn about two axes, and what it looks like.
#   Does not look whether there was an object to be had.
# Entry: its place, the board and its paint, 1 for the third rider's or 2 for
#   the fourth's. Exit: nothing; menu_object_b is the object.
.section .text.EndBoardMake, "ax", @progbits
.globl EndBoardMake
EndBoardMake:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    sw $a3, 0x2C($sp)
    sw $ra, 0x14($sp)
    sw $a1, 0x24($sp)
    sw $a2, 0x28($sp)
    lbu $a3, 0x37($sp)
    lui $a0, %hi(EndBoardGlideIn)
    addiu $a0, $a0, %lo(EndBoardGlideIn)
    li $a2, 0x64
    jal ObjectMakeWithArg
     move $a1, $zero
    lui $a3, %hi(menu_object_b)
    lw $t6, 0x20($sp)
    addiu $a3, $a3, %lo(menu_object_b)
    sw $v0, 0x0($a3)
    sw $t6, 0x2C($v0)
    lw $t7, 0x24($sp)
    addiu $a0, $v0, 0x18
    sw $t7, 0x30($v0)
    lw $t8, 0x28($sp)
    li $a1, 0x400
    sw $t8, 0x34($v0)
    sw $v0, 0x1C($sp)
    jal TurnYX
     li $a2, 0x400
    lw $v1, 0x1C($sp)
    lhu $t9, 0x2E($sp)
    nop
    sh $t9, 0x38($v1)
    lhu $t0, 0x32($sp)
    nop
    sh $t0, 0x3A($v1)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8003B39C EndBoardDraw
# WHAT IT DOES: Draws one of the ending's boards.
# HOW: Turns its form into a matrix; nothing is drawn when there is no room
#   for one.
# Entry: the board. Exit: nothing.
.section .text.EndBoardDraw, "ax", @progbits
.globl EndBoardDraw
EndBoardDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    move $a3, $a0
    sw $a3, 0x18($sp)
    jal MatrixMake
     addiu $a0, $a0, 0x18
    lw $a3, 0x18($sp)
    beq $v0, $zero, 1f
     move $a0, $v0
    lh $a1, 0x38($a3)
    lh $a2, 0x3A($a3)
    jal BoardDraw
     nop
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003B3E0 EndBoardLie
# WHAT IT DOES: A board that lies where it fell.
# HOW: Drawn until step 0x1B of the scene, then given back.
# Entry: the board. Exit: nothing.
.section .text.EndBoardLie, "ax", @progbits
.globl EndBoardLie
EndBoardLie:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x1B
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     move $a2, $a0
    jal ObjectFree
     nop
    b 2f
     lw $ra, 0x14($sp)
1:
    lui $a0, %hi(scene_draw_lists)
    lui $a1, %hi(EndBoardDraw)
    addiu $a1, $a1, %lo(EndBoardDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_lists)
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003B430 EndBoardFly
# WHAT IT DOES: A board in flight, spinning, until it lands or has left the
#   picture.
# HOW: x moves by a fixed step and y by one that falls every frame. The turn
#   is made anew from the timer. The third rider's flies out to the right; the
#   fourth's comes down after 20 frames at a set height, tilted in the snow.
# Entry: the board. Exit: nothing.
.section .text.EndBoardFly, "ax", @progbits
.globl EndBoardFly
EndBoardFly:
    addiu $sp, $sp, -0x70
    sw $ra, 0x1C($sp)
    sw $s0, 0x18($sp)
    lhu $t6, 0x3C($a0)
    lhu $t8, 0x10($a0)
    li $at, 0x1
    addiu $t7, $t6, 0x1
    move $s0, $a0
    bne $t8, $at, 3f
     sh $t7, 0x3C($a0)
    andi $v0, $t7, 0xFFFF
    slti $at, $v0, 0x6
    beq $at, $zero, 1f
     sll $t4, $v0, 2
    sll $t0, $v0, 2
    addu $t0, $t0, $v0
    sll $t0, $t0, 2
    lw $t9, 0x30($a0)
    addu $t0, $t0, $v0
    sll $t0, $t0, 12
    lui $at, 0x8                         # 0x00080000
    subu $t1, $t9, $t0
    addu $t2, $t1, $at
    b 2f
     sw $t2, 0x30($a0)
1:
    addu $t4, $t4, $v0
    sll $t4, $t4, 2
    lw $t3, 0x30($s0)
    addu $t4, $t4, $v0
    sll $t4, $t4, 12
    lui $at, 0x12                        # 0x00124000
    ori $at, $at, 0x4000
    subu $t5, $t3, $t4
    addu $t6, $t5, $at
    sw $t6, 0x30($s0)
2:
    lw $t7, 0x2C($s0)
    lui $at, 0xC                         # 0x000C0000
    addu $t8, $t7, $at
    b 6f
     sw $t8, 0x2C($s0)
3:
    lhu $v0, 0x3C($s0)
    nop
    slti $at, $v0, 0x5
    beq $at, $zero, 4f
     sll $t4, $v0, 3
    lw $t9, 0x30($s0)
    sll $t0, $v0, 15
    lui $at, 0x4                         # 0x00040000
    subu $t1, $t9, $t0
    addu $t2, $t1, $at
    b 5f
     sw $t2, 0x30($s0)
4:
    lw $t3, 0x30($s0)
    subu $t4, $t4, $v0
    sll $t4, $t4, 11
    lui $at, 0xFFFE                      # 0xFFFE8800
    ori $at, $at, 0x8800
    subu $t5, $t3, $t4
    addu $t6, $t5, $at
    sw $t6, 0x30($s0)
5:
    lw $t7, 0x2C($s0)
    lui $at, 0x1                         # 0x0001D000
    ori $at, $at, 0xD000
    addu $t8, $t7, $at
    sw $t8, 0x2C($s0)
6:
    addiu $a0, $sp, 0x48
    li $a1, 0x400
    jal TurnYX
     li $a2, 0x400
    lhu $t9, 0x10($s0)
    li $at, 0x1
    bne $t9, $at, 7f
     addiu $a0, $sp, 0x28
    lhu $t0, 0x3C($s0)
    li $t2, 0x1000
    sll $t1, $t0, 6
    subu $a1, $t2, $t1
    sll $t3, $a1, 16
    sra $a1, $t3, 16
    jal TurnZ
     addiu $a0, $sp, 0x28
    b 8f
     addiu $a2, $s0, 0x18
7:
    lhu $t5, 0x3C($s0)
    li $t7, 0x1000
    sll $t6, $t5, 2
    addu $t6, $t6, $t5
    sll $t6, $t6, 3
    subu $a1, $t7, $t6
    sll $t8, $a1, 16
    jal TurnZ
     sra $a1, $t8, 16
    addiu $a2, $s0, 0x18
8:
    sw $a2, 0x24($sp)
    addiu $a0, $sp, 0x48
    jal TurnJoin
     addiu $a1, $sp, 0x28
    lhu $t0, 0x10($s0)
    li $at, 0x1
    bne $t0, $at, 9f
     nop
    lw $t2, 0x2C($s0)
    lui $at, 0x190                       # 0x01900000
    slt $at, $t2, $at
    bne $at, $zero, 10f
     move $a0, $s0
    lui $a1, %hi(EndBoardLie)
    sh $zero, 0x3C($s0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndBoardLie)
    b 10f
     nop
9:
    lhu $t1, 0x3C($s0)
    li $at, 0x14
    bne $t1, $at, 10f
     lui $t3, 0x8                         # 0x0008BD1E
    ori $t3, $t3, 0xBD1E
    lui $a1, %hi(EndBoardLie)
    sh $zero, 0x3C($s0)
    sw $t3, 0x30($s0)
    addiu $a1, $a1, %lo(EndBoardLie)
    jal ObjectSetUpdate
     move $a0, $s0
    addiu $a0, $sp, 0x48
    li $a1, 0x400
    jal TurnYX
     li $a2, 0x400
    addiu $a0, $sp, 0x28
    jal TurnZ
     li $a1, 0xC00
    lw $a2, 0x24($sp)
    addiu $a0, $sp, 0x48
    jal TurnJoin
     addiu $a1, $sp, 0x28
    addiu $a0, $sp, 0x48
    jal TurnX
     li $a1, 0x300
    lw $t5, 0x24($sp)
    addiu $t4, $sp, 0x28
    lw $at, 0x0($t5)
    addiu $a0, $sp, 0x28
    sw $at, 0x0($t4)
    lw $t6, 0x4($t5)
    addiu $a1, $sp, 0x48
    sw $t6, 0x4($t4)
    lw $at, 0x8($t5)
    nop
    sw $at, 0x8($t4)
    lw $t6, 0xC($t5)
    nop
    sw $t6, 0xC($t4)
    lw $at, 0x10($t5)
    nop
    sw $at, 0x10($t4)
    lw $t6, 0x14($t5)
    nop
    sw $t6, 0x14($t4)
    lw $at, 0x18($t5)
    nop
    sw $at, 0x18($t4)
    lw $t6, 0x1C($t5)
    nop
    sw $t6, 0x1C($t4)
    lw $a2, 0x24($sp)
    jal TurnJoin
     nop
10:
    lui $a0, %hi(scene_draw_lists)
    lui $a1, %hi(EndBoardDraw)
    addiu $a1, $a1, %lo(EndBoardDraw)
    addiu $a0, $a0, %lo(scene_draw_lists)
    jal DrawQueueAdd
     move $a2, $s0
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x70

# @routine 8003B6F0 EndBoardWait
# WHAT IT DOES: A board that has come in and waits to fly off.
# HOW: Flies at step 0x15 of the scene.
# Entry: the board. Exit: nothing.
.section .text.EndBoardWait, "ax", @progbits
.globl EndBoardWait
EndBoardWait:
    lui $t6, %hi(ending_step)
    lhu $t6, %lo(ending_step)($t6)
    addiu $sp, $sp, -0x18
    li $at, 0x15
    sw $ra, 0x14($sp)
    bne $t6, $at, 1f
     sw $a0, 0x18($sp)
    lui $a1, %hi(EndBoardFly)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(EndBoardFly)
1:
    lui $a0, %hi(scene_draw_lists)
    lui $a1, %hi(EndBoardDraw)
    lw $a2, 0x18($sp)
    addiu $a1, $a1, %lo(EndBoardDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_lists)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8003B740 EndBoardGlideIn
# WHAT IT DOES: A board that glides in from the right beside its rider.
# HOW: x falls as fast as the riders' does, for 162 frames.
# Entry: the board. Exit: nothing.
.section .text.EndBoardGlideIn, "ax", @progbits
.globl EndBoardGlideIn
EndBoardGlideIn:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $t6, 0x2C($a0)
    lhu $t8, 0x3C($a0)
    lui $at, 0xFFFB                      # 0xFFFB8000
    ori $at, $at, 0x8000
    addu $t7, $t6, $at
    addiu $t9, $t8, 0x1
    andi $t0, $t9, 0xFFFF
    li $at, 0xA2
    move $a2, $a0
    sw $t7, 0x2C($a0)
    bne $t0, $at, 1f
     sh $t9, 0x3C($a0)
    sh $zero, 0x3C($a0)
    lui $a1, %hi(EndBoardWait)
    addiu $a1, $a1, %lo(EndBoardWait)
    jal ObjectSetUpdate
     sw $a2, 0x18($sp)
    lw $a2, 0x18($sp)
    nop
1:
    lui $a0, %hi(scene_draw_lists)
    lui $a1, %hi(EndBoardDraw)
    addiu $a1, $a1, %lo(EndBoardDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_lists)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
