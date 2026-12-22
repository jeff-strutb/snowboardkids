# The SELECTION COMPLETE signs over the windows of the players who have chosen
# their boards.

.set noreorder
.set noat
.set nomacro

# @routine 80028C68 BoardDoneSignsDraw
# WHAT IT DOES: Draws the signs that are there, each with its text.
# HOW: With two players a sign is four pieces wide and lies under the other,
#   with more it is two pieces and stands in the player's quarter.
# Entry: the signs. Exit: nothing.
.section .text.BoardDoneSignsDraw, "ax", @progbits
.globl BoardDoneSignsDraw
BoardDoneSignsDraw:
    addiu $sp, $sp, -0x58
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    sw $s4, 0x40($sp)
    sw $s0, 0x30($sp)
    move $s0, $a0
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    blez $v0, 5f
     move $s4, $zero
    lui $s6, %hi(selection_complete_text)
    lui $s5, %hi(loaded_blocks)
    addiu $s5, $s5, %lo(loaded_blocks)
    addiu $s6, $s6, %lo(selection_complete_text)
    move $s3, $a0
    li $fp, 0x8C
    li $s7, 0x2
1:
    lhu $t6, 0x1C($s3)
    nop
    beq $t6, $zero, 3f
     nop
    bne $s7, $v0, 2f
     sll $s1, $s4, 2
    subu $s1, $s1, $s4
    sll $s1, $s1, 3
    addu $s1, $s1, $s4
    lh $a0, 0x48($s5)
    jal MemoryAddress
     sll $s1, $s1, 2
    lh $t7, 0x1A($s0)
    lh $a0, 0x18($s0)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    lhu $t2, 0x1C($s3)
    addu $a1, $t7, $s1
    sll $t8, $a1, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    move $a3, $zero
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    lh $a0, 0x48($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $t5, 0x1A($s0)
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    lhu $t0, 0x1C($s3)
    addiu $a0, $a0, 0x40
    addu $a1, $t5, $s1
    sll $t6, $a1, 16
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    sra $a1, $t6, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x1
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    lh $a0, 0x48($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $t3, 0x1A($s0)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    lhu $t8, 0x1C($s3)
    addiu $a0, $a0, 0x78
    addu $a1, $t3, $s1
    sll $t4, $a1, 16
    sll $t1, $a0, 16
    sra $a0, $t1, 16
    sra $a1, $t4, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x1
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lh $a0, 0x48($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $t1, 0x1A($s0)
    li $t4, 0x20
    li $t5, 0x20
    sw $t5, 0x14($sp)
    sw $t4, 0x10($sp)
    sw $zero, 0x18($sp)
    lhu $t6, 0x1C($s3)
    addiu $a0, $a0, 0xB0
    addu $a1, $t1, $s1
    sll $t2, $a1, 16
    sll $t9, $a0, 16
    sra $a0, $t9, 16
    sra $a1, $t2, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x2
    jal SheetSpriteDrawLit
     sw $t6, 0x1C($sp)
    lh $t9, 0x1A($s0)
    lh $a0, 0x18($s0)
    addu $a1, $t9, $s1
    lhu $t2, 0x1C($s3)
    addiu $a1, $a1, 0xC
    addiu $a0, $a0, 0x2E
    sll $t7, $a0, 16
    sll $t0, $a1, 16
    sra $a1, $t0, 16
    sra $a0, $t7, 16
    sw $zero, 0x14($sp)
    move $a2, $s6
    move $a3, $zero
    jal TextDrawColour
     sw $t2, 0x10($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    b 4f
     addiu $s4, $s4, 0x1
2:
    lh $a0, 0x48($s5)
    jal MemoryAddress
     nop
    slti $t3, $s4, 0x2
    xori $t3, $t3, 0x1
    multu $t3, $fp
    andi $s2, $s4, 0x1
    lh $t4, 0x18($s0)
    lh $t8, 0x1A($s0)
    sll $t7, $s2, 2
    subu $t7, $t7, $s2
    sll $t7, $t7, 3
    addu $t7, $t7, $s2
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sll $s2, $t7, 2
    sw $zero, 0x18($sp)
    mflo $s1
    lhu $t3, 0x1C($s3)
    addu $a0, $t4, $s1
    addu $a1, $t8, $s2
    sll $t9, $a1, 16
    sll $t5, $a0, 16
    sra $a0, $t5, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x8
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lh $a0, 0x48($s5)
    jal MemoryAddress
     nop
    lh $t4, 0x18($s0)
    lh $t7, 0x1A($s0)
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a0, $t4, $s1
    lhu $t2, 0x1C($s3)
    addiu $a0, $a0, 0x40
    addu $a1, $t7, $s2
    sll $t8, $a1, 16
    sll $t5, $a0, 16
    sra $a0, $t5, 16
    sra $a1, $t8, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x9
    jal SheetSpriteDrawLit
     sw $t2, 0x1C($sp)
    lh $t3, 0x18($s0)
    lh $t6, 0x1A($s0)
    addu $a0, $t3, $s1
    addu $a1, $t6, $s2
    lhu $t9, 0x1C($s3)
    addiu $a1, $a1, 0x3
    addiu $a0, $a0, 0x24
    sll $t4, $a0, 16
    sll $t7, $a1, 16
    sra $a1, $t7, 16
    sra $a0, $t4, 16
    sw $zero, 0x14($sp)
    move $a2, $s6
    li $a3, 0x1
    jal TextDrawColour
     sw $t9, 0x10($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    nop
3:
    addiu $s4, $s4, 0x1
4:
    slt $at, $s4, $v0
    bne $at, $zero, 1b
     addiu $s3, $s3, 0x2
5:
    lw $ra, 0x54($sp)
    lw $s0, 0x30($sp)
    lw $s1, 0x34($sp)
    lw $s2, 0x38($sp)
    lw $s3, 0x3C($sp)
    lw $s4, 0x40($sp)
    lw $s5, 0x44($sp)
    lw $s6, 0x48($sp)
    lw $s7, 0x4C($sp)
    lw $fp, 0x50($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 80028FF0 BoardDoneSignsUpdate
# WHAT IT DOES: Brings up a player's sign once his board is taken and removes
#   it when he goes back; ends the menu when all have chosen.
# HOW: Alpha 1 starts the fade in. When board_menu_leave_frames is 0x10 every player's menu_stage becomes 3.
# Entry: the signs. Exit: nothing; the object is freed at the end.
.section .text.BoardDoneSignsUpdate, "ax", @progbits
.globl BoardDoneSignsUpdate
BoardDoneSignsUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $ra, %hi(player_count)
    addiu $ra, $ra, %lo(player_count)
    lbu $t6, 0x0($ra)
    lui $t0, %hi(menu_object_b)
    lui $t5, %hi(menu_object_c)
    lw $t0, %lo(menu_object_b)($t0)
    lw $t5, %lo(menu_object_c)($t5)
    move $a2, $a0
    blez $t6, 6f
     move $a1, $zero
    li $t4, 0x1
    li $t3, 0x100
    li $t2, 0x100
    li $t1, 0x1
    li $a3, 0x4
1:
    lhu $v1, 0x1C($a0)
    sll $t7, $a1, 2
    bne $v1, $zero, 3f
     subu $t7, $t7, $a1
    beq $t0, $zero, 5f
     addu $t7, $t0, $a1
    lbu $t8, 0x100($t7)
    addu $t9, $t5, $a1
    beq $a3, $t8, 2f
     nop
    lbu $t6, 0x100($t9)
    nop
    bne $a3, $t6, 5f
     nop
2:
    b 5f
     sh $t1, 0x1C($a0)
3:
    sll $t7, $t7, 5
    addu $t7, $t7, $a1
    sll $t7, $t7, 2
    subu $t7, $t7, $a1
    lui $t8, %hi(riders)
    addiu $t8, $t8, %lo(riders)
    sll $t7, $t7, 2
    beq $t2, $v1, 4f
     addu $v0, $t7, $t8
    addiu $t9, $v1, 0x30
    andi $t6, $t9, 0xFFFF
    slti $at, $t6, 0x100
    bne $at, $zero, 4f
     sh $t9, 0x1C($a0)
    sh $t3, 0x1C($a0)
4:
    lbu $t7, 0x8($v0)
    nop
    bne $t4, $t7, 5f
     nop
    sh $zero, 0x1C($a0)
5:
    lbu $t8, 0x0($ra)
    addiu $a1, $a1, 0x1
    slt $at, $a1, $t8
    bne $at, $zero, 1b
     addiu $a0, $a0, 0x2
6:
    lui $t9, %hi(board_menu_leave_frames)
    lbu $t9, %lo(board_menu_leave_frames)($t9)
    li $at, 0x10
    bne $t9, $at, 8f
     lui $a0, %hi(front_draw_list)
    move $a0, $a2
    jal ObjectFree
     move $a1, $zero
    lui $ra, %hi(player_count)
    addiu $ra, $ra, %lo(player_count)
    lbu $v1, 0x0($ra)
    lui $t6, %hi(riders)
    blez $v1, 9f
     addiu $v0, $t6, %lo(riders)
    sll $t7, $v1, 2
    subu $t7, $t7, $v1
    sll $t7, $t7, 5
    addu $t7, $t7, $v1
    sll $t7, $t7, 2
    subu $t7, $t7, $v1
    sll $t7, $t7, 2
    addu $a0, $t7, $v0
    li $v1, 0x3
7:
    addiu $v0, $v0, 0x60C
    sltu $at, $v0, $a0
    bne $at, $zero, 7b
     sb $v1, -0x604($v0)
    b 10f
     lw $ra, 0x14($sp)
8:
    lui $a1, %hi(BoardDoneSignsDraw)
    addiu $a1, $a1, %lo(BoardDoneSignsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
9:
    lw $ra, 0x14($sp)
10:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002916C BoardDoneSignsInit
# WHAT IT DOES: Starts the signs, none of them there yet.
# HOW: The first sign's place depends on whether two or more windows stand.
# Entry: the object. Exit: nothing.
.section .text.BoardDoneSignsInit, "ax", @progbits
.globl BoardDoneSignsInit
BoardDoneSignsInit:
    lui $a1, %hi(player_count)
    addiu $a1, $a1, %lo(player_count)
    lbu $t6, 0x0($a1)
    addiu $sp, $sp, -0x18
    li $at, 0x2
    bne $t6, $at, 1f
     sw $ra, 0x14($sp)
    li $t7, -0x6E
    li $t8, -0x4C
    sh $t7, 0x18($a0)
    b 2f
     sh $t8, 0x1A($a0)
1:
    li $t9, -0x8C
    li $t0, -0x46
    sh $t9, 0x18($a0)
    sh $t0, 0x1A($a0)
2:
    lbu $t1, 0x0($a1)
    move $v0, $zero
    blez $t1, 4f
     move $v1, $a0
3:
    sh $zero, 0x1C($v1)
    lbu $t2, 0x0($a1)
    addiu $v0, $v0, 0x1
    slt $at, $v0, $t2
    bne $at, $zero, 3b
     addiu $v1, $v1, 0x2
4:
    lui $a1, %hi(BoardDoneSignsUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(BoardDoneSignsUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800291F0 BoardMenuPartEnded
# WHAT IT DOES: Nothing: the parts of the board menu call it as they end, each
#   with its number.
# HOW: Returns.
# Entry: the part, 1 to 8. Exit: nothing.
.section .text.BoardMenuPartEnded, "ax", @progbits
.globl BoardMenuPartEnded
BoardMenuPartEnded:
    jr $ra
     sw $a0, 0x0($sp)
