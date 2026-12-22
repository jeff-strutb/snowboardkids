# The warning a player gets who rides with the board the wrong way round.

.set noreorder
.set noat
.set nomacro

# @routine 80057694 BoardReverseDraw
# WHAT IT DOES: Draws "Board Reverse" in the player's own view.
# HOW: In two colours by turns, one frame each.
# Entry: the object. Exit: nothing.
.section .text.BoardReverseDraw, "ax", @progbits
.globl BoardReverseDraw
BoardReverseDraw:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a0, 0x18($sp)
    lui $t8, %hi(view_number)
    lbu $t8, %lo(view_number)($t8)
    lhu $t7, 0x10($a0)
    move $t6, $a0
    bne $t7, $t8, 2f
     lui $t9, %hi(frames_built)
    lh $t9, %lo(frames_built)($t9)
    lw $t1, 0x18($sp)
    andi $t0, $t9, 0x1
    beq $t0, $zero, 1f
     li $a0, -0x34
    lh $a1, 0x1C($t6)
    lui $a2, %hi(D_800E1220)
    addiu $a2, $a2, %lo(D_800E1220)
    li $a0, -0x34
    jal SmallLettersWrite
     move $a3, $zero
    b 3f
     lw $ra, 0x14($sp)
1:
    lh $a1, 0x1C($t1)
    lui $a2, %hi(D_800E1230)
    addiu $a2, $a2, %lo(D_800E1230)
    jal SmallLettersWrite
     li $a3, 0x1
2:
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057710 BoardReverseUpdate
# WHAT IT DOES: Watches a player's board and shows the sign once it has been
#   reversed for half a second.
# HOW: Counts frames up to 30 while the flag is set; any other flag of
#   OFF_BOARD starts the count again.
# Entry: the object. Exit: nothing.
.section .text.BoardReverseUpdate, "ax", @progbits
.globl BoardReverseUpdate
BoardReverseUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lhu $t6, 0x10($a0)
    lui $v0, %hi(riders+0x2FC)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 5
    addu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    addu $v0, $v0, $t7
    lw $v0, %lo(riders+0x2FC)($v0)
    move $a2, $a0
    andi $t8, $v0, 0x400
    beq $t8, $zero, 1f
     lui $a1, %hi(BoardReverseDraw)
    lw $v1, 0x18($a0)
    nop
    sltiu $at, $v1, 0x1E
    beq $at, $zero, 2f
     addiu $t9, $v1, 0x1
    lhu $t0, 0x10($a0)
    lui $v0, %hi(riders+0x2FC)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 5
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    addu $v0, $v0, $t1
    sw $t9, 0x18($a0)
    lw $v0, %lo(riders+0x2FC)($v0)
    b 3f
     andi $t4, $v0, 0x1040
1:
    lhu $t2, 0x10($a2)
    lui $v0, %hi(riders+0x2FC)
    sll $t3, $t2, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 5
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 2
    addu $v0, $v0, $t3
    sw $zero, 0x18($a2)
    lw $v0, %lo(riders+0x2FC)($v0)
    nop
2:
    andi $t4, $v0, 0x1040
3:
    beq $t4, $zero, 4f
     lui $a0, %hi(view_text_list)
    sw $zero, 0x18($a2)
4:
    lw $t5, 0x18($a2)
    addiu $a0, $a0, %lo(view_text_list)
    sltiu $at, $t5, 0x1E
    bne $at, $zero, 5f
     lw $ra, 0x14($sp)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(BoardReverseDraw)
    lw $ra, 0x14($sp)
5:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80057810 BoardReverseInit
# WHAT IT DOES: Sets up the sign.
# HOW: A little lower on a divided screen.
# Entry: the object. Exit: nothing.
.section .text.BoardReverseInit, "ax", @progbits
.globl BoardReverseInit
BoardReverseInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x10
    sh $t6, 0x1C($a0)
    lui $t7, %hi(player_count)
    lbu $t7, %lo(player_count)($t7)
    li $at, 0x1
    beq $t7, $at, 1f
     lui $a1, %hi(BoardReverseUpdate)
    li $t8, -0x8
    sh $t8, 0x1C($a0)
1:
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BoardReverseUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
