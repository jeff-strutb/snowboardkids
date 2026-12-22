# The marks for a board's three qualities on the board menu: stars for one or
# two players, numbers for more.

.set noreorder
.set noat
.set nomacro

# @routine 800263D8 BoardStatsDraw
# WHAT IT DOES: Draws the marks of the board under each player's cursor.
# HOW: The first level's three boards and the special ones each have their own
#   line; the special ones show question marks. A single player's marks are hidden
#   once he has chosen and while the cursor is on the way back.
# Entry: the marks. Exit: nothing.
.section .text.BoardStatsDraw, "ax", @progbits
.globl BoardStatsDraw
BoardStatsDraw:
    addiu $sp, $sp, -0x80
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    sw $s4, 0x40($sp)
    slti $at, $v0, 0x3
    move $s4, $a0
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    beq $at, $zero, 1f
     sw $s0, 0x30($sp)
    li $t6, 0x10
    b 2f
     sh $t6, 0x72($sp)
1:
    li $t7, 0x11
    sh $t7, 0x72($sp)
2:
    blez $v0, 27f
     move $s7, $zero
    lui $s5, %hi(loaded_blocks)
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
    addiu $s5, $s5, %lo(loaded_blocks)
    li $fp, 0x3
    li $a2, 0x60C
3:
    slti $at, $v0, 0x2
    beq $at, $zero, 4f
     slti $at, $v0, 0x2
    multu $s7, $a2
    mflo $t8
    addu $t9, $a1, $t8
    lbu $t0, 0x8($t9)
    nop
    bne $t0, $zero, 26f
     slti $at, $v0, 0x2
4:
    beq $at, $zero, 5f
     li $at, 0x1
    bne $v0, $at, 26f
     nop
    lui $t1, %hi(board_menu+0x2E)
    lbu $t1, %lo(board_menu+0x2E)($t1)
    nop
    bne $t1, $zero, 26f
     nop
5:
    multu $s7, $a2
    sll $t4, $s7, 1
    addu $s3, $s4, $t4
    mflo $t2
    addu $t3, $a1, $t2
    lbu $v1, 0x6($t3)
    nop
    slti $at, $v1, 0x9
    bne $at, $zero, 6f
     move $v0, $v1
    slti $at, $v0, 0xC
    beq $at, $zero, 6f
     nop
    b 9f
     andi $s0, $v1, 0xFFFF
6:
    div $zero, $v0, $fp
    bne $fp, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $fp, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v0, $at, 8f
     nop
    break 6
8:
    mfhi $s0
    andi $t5, $s0, 0xFFFF
    move $s0, $t5
9:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $a1, 0x20($s3)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    sw $zero, 0x18($sp)
    lh $t8, 0x28($s4)
    lhu $a3, 0x72($sp)
    sw $zero, 0x20($sp)
    move $a2, $v0
    jal SheetSpriteDrawLit
     sw $t8, 0x1C($sp)
    lui $t9, %hi(player_count)
    lbu $t9, %lo(player_count)($t9)
    nop
    slti $at, $t9, 0x3
    beq $at, $zero, 19f
     slti $at, $s0, 0x9
    bne $at, $zero, 10f
     move $s6, $s0
    lh $a0, 0x18($s3)
    lh $t2, 0x28($s4)
    addiu $a0, $a0, 0x38
    sll $t0, $a0, 16
    lh $a1, 0x20($s3)
    lui $a2, %hi(D_800E0DA0)
    addiu $a2, $a2, %lo(D_800E0DA0)
    sra $a0, $t0, 16
    move $a3, $zero
    jal AsciiTextDraw
     sw $t2, 0x10($sp)
    b 12f
     slti $at, $s6, 0x9
10:
    multu $s6, $fp
    lui $t4, %hi(board_marks)
    addiu $t4, $t4, %lo(board_marks)
    move $s1, $zero
    mflo $t3
    addu $s2, $t3, $t4
    lbu $t5, 0x0($s2)
    nop
    blez $t5, 12f
     slti $at, $s6, 0x9
    move $s0, $zero
11:
    lh $a0, 0x48($s5)
    jal MemoryAddress
     nop
    lh $t6, 0x18($s3)
    lh $a1, 0x20($s3)
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a0, $t6, $s0
    lh $t3, 0x28($s4)
    addiu $a0, $a0, 0x38
    addiu $a1, $a1, -0x2
    sll $t9, $a1, 16
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sra $a1, $t9, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x25
    jal SheetSpriteDrawLit
     sw $t3, 0x1C($sp)
    lbu $t4, 0x0($s2)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t4
    bne $at, $zero, 11b
     addiu $s0, $s0, 0xC
    slti $at, $s6, 0x9
12:
    bne $at, $zero, 13f
     lui $a2, %hi(D_800E0DA4)
    lh $a0, 0x18($s3)
    lh $a1, 0x20($s3)
    lh $t9, 0x28($s4)
    addiu $a0, $a0, 0x38
    addiu $a1, $a1, 0xC
    sll $t7, $a1, 16
    sll $t5, $a0, 16
    sra $a0, $t5, 16
    sra $a1, $t7, 16
    addiu $a2, $a2, %lo(D_800E0DA4)
    move $a3, $zero
    jal AsciiTextDraw
     sw $t9, 0x10($sp)
    b 15f
     slti $at, $s6, 0x9
13:
    multu $s6, $fp
    lui $t1, %hi(board_marks)
    addiu $t1, $t1, %lo(board_marks)
    move $s1, $zero
    mflo $t0
    addu $s2, $t0, $t1
    lbu $t2, 0x1($s2)
    nop
    blez $t2, 15f
     slti $at, $s6, 0x9
    move $s0, $zero
14:
    lh $a0, 0x48($s5)
    jal MemoryAddress
     nop
    lh $t3, 0x18($s3)
    lh $a1, 0x20($s3)
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a0, $t3, $s0
    lh $t0, 0x28($s4)
    addiu $a0, $a0, 0x38
    addiu $a1, $a1, 0xA
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x25
    jal SheetSpriteDrawLit
     sw $t0, 0x1C($sp)
    lbu $t1, 0x1($s2)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t1
    bne $at, $zero, 14b
     addiu $s0, $s0, 0xC
    slti $at, $s6, 0x9
15:
    bne $at, $zero, 16f
     lui $a2, %hi(D_800E0DA8)
    lh $a0, 0x18($s3)
    lh $a1, 0x20($s3)
    lh $t6, 0x28($s4)
    addiu $a0, $a0, 0x38
    addiu $a1, $a1, 0x18
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    addiu $a2, $a2, %lo(D_800E0DA8)
    move $a3, $zero
    jal AsciiTextDraw
     sw $t6, 0x10($sp)
    b 18f
     nop
16:
    multu $s6, $fp
    lui $t8, %hi(board_marks)
    addiu $t8, $t8, %lo(board_marks)
    move $s1, $zero
    mflo $t7
    addu $s2, $t7, $t8
    lbu $t9, 0x2($s2)
    nop
    blez $t9, 18f
     nop
    move $s0, $zero
17:
    lh $a0, 0x48($s5)
    jal MemoryAddress
     nop
    lh $t0, 0x18($s3)
    lh $a1, 0x20($s3)
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    sw $zero, 0x18($sp)
    addu $a0, $t0, $s0
    lh $t7, 0x28($s4)
    addiu $a0, $a0, 0x38
    addiu $a1, $a1, 0x16
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x25
    jal SheetSpriteDrawLit
     sw $t7, 0x1C($sp)
    lbu $t8, 0x2($s2)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $t8
    bne $at, $zero, 17b
     addiu $s0, $s0, 0xC
18:
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    b 24f
     slti $at, $v0, 0x2
19:
    slti $at, $s0, 0x9
    bne $at, $zero, 20f
     move $s6, $s0
    li $t9, 0x3F
    sb $t9, 0x6C($sp)
    sb $zero, 0x6D($sp)
20:
    slti $at, $s6, 0x9
    beq $at, $zero, 21f
     nop
    multu $s6, $fp
    lui $a2, %hi(board_marks)
    lui $a1, %hi(D_800E0DAC)
    addiu $a1, $a1, %lo(D_800E0DAC)
    addiu $a0, $sp, 0x6C
    mflo $t0
    addu $a2, $a2, $t0
    lbu $a2, %lo(board_marks)($a2)
    jal sprintf
     nop
21:
    lh $a0, 0x18($s3)
    lh $t3, 0x28($s4)
    addiu $a0, $a0, 0x34
    sll $t1, $a0, 16
    lh $a1, 0x20($s3)
    sra $a0, $t1, 16
    addiu $a2, $sp, 0x6C
    move $a3, $zero
    jal AsciiTextDraw
     sw $t3, 0x10($sp)
    slti $at, $s6, 0x9
    beq $at, $zero, 22f
     nop
    multu $s6, $fp
    lui $a2, %hi(board_marks+0x1)
    lui $a1, %hi(D_800E0DB0)
    addiu $a1, $a1, %lo(D_800E0DB0)
    addiu $a0, $sp, 0x6C
    mflo $t4
    addu $a2, $a2, $t4
    lbu $a2, %lo(board_marks+0x1)($a2)
    jal sprintf
     nop
22:
    lh $a0, 0x18($s3)
    lh $a1, 0x20($s3)
    lh $t9, 0x28($s4)
    addiu $a0, $a0, 0x34
    addiu $a1, $a1, 0x8
    sll $t7, $a1, 16
    sll $t5, $a0, 16
    sra $a0, $t5, 16
    sra $a1, $t7, 16
    addiu $a2, $sp, 0x6C
    move $a3, $zero
    jal AsciiTextDraw
     sw $t9, 0x10($sp)
    slti $at, $s6, 0x9
    beq $at, $zero, 23f
     nop
    multu $s6, $fp
    lui $a2, %hi(board_marks+0x2)
    lui $a1, %hi(D_800E0DB4)
    addiu $a1, $a1, %lo(D_800E0DB4)
    addiu $a0, $sp, 0x6C
    mflo $t0
    addu $a2, $a2, $t0
    lbu $a2, %lo(board_marks+0x2)($a2)
    jal sprintf
     nop
23:
    lh $a0, 0x18($s3)
    lh $a1, 0x20($s3)
    lh $t5, 0x28($s4)
    addiu $a0, $a0, 0x34
    addiu $a1, $a1, 0x10
    sll $t3, $a1, 16
    sll $t1, $a0, 16
    sra $a0, $t1, 16
    sra $a1, $t3, 16
    addiu $a2, $sp, 0x6C
    move $a3, $zero
    jal AsciiTextDraw
     sw $t5, 0x10($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    nop
    slti $at, $v0, 0x2
24:
    bne $at, $zero, 26f
     li $at, 0x2
    bne $v0, $at, 25f
     li $s1, 0x1
    b 25f
     move $s1, $zero
25:
    lh $a0, 0x42($s5)
    jal MemoryAddress
     nop
    slti $t3, $s7, 0x2
    xori $t3, $t3, 0x1
    andi $t8, $s7, 0x1
    sll $t9, $t8, 2
    sll $t4, $t3, 3
    sll $t6, $s1, 3
    lui $t1, %hi(board_marks_number_places)
    addiu $t1, $t1, %lo(board_marks_number_places)
    addu $t0, $t6, $t9
    addu $t4, $t4, $t3
    sll $t4, $t4, 2
    addu $v1, $t0, $t1
    lh $t2, 0x0($v1)
    subu $t4, $t4, $t3
    li $t6, 0x20
    li $t8, 0x20
    sw $t8, 0x10($sp)
    sw $t6, 0x14($sp)
    sll $t4, $t4, 2
    sw $zero, 0x18($sp)
    lh $t9, 0x28($s4)
    addu $a0, $t2, $t4
    sll $t5, $a0, 16
    lh $a1, 0x2($v1)
    sra $a0, $t5, 16
    sw $zero, 0x20($sp)
    move $a2, $v0
    li $a3, 0x12
    jal SheetSpriteDrawLit
     sw $t9, 0x1C($sp)
    lui $v0, %hi(player_count)
    lbu $v0, %lo(player_count)($v0)
    nop
26:
    addiu $s7, $s7, 0x1
    slt $at, $s7, $v0
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
    bne $at, $zero, 3b
     li $a2, 0x60C
27:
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
     addiu $sp, $sp, 0x80

# @routine 80026A54 BoardStatsUpdate
# WHAT IT DOES: Fades the marks in, and out when the menu ends.
# HOW: Steps by the first rider's menu_stage and the menu's flow.
# Entry: the marks. Exit: nothing.
.section .text.BoardStatsUpdate, "ax", @progbits
.globl BoardStatsUpdate
BoardStatsUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v1, 0x2A($a0)
    move $a2, $a0
    beq $v1, $zero, 1f
     li $at, 0x1
    beq $v1, $at, 3f
     lui $t1, %hi(riders+0x8)
    li $at, 0x2
    beq $v1, $at, 6f
     li $at, 0x3
    beq $v1, $at, 8f
     li $t0, 0x4
    b 9f
     li $at, 0x4
1:
    lh $t6, 0x28($a2)
    li $t9, 0x100
    addiu $t7, $t6, 0x26
    sh $t7, 0x28($a2)
    lh $t8, 0x28($a2)
    li $t0, 0x1
    slti $at, $t8, 0x100
    bne $at, $zero, 2f
     nop
    sh $t9, 0x28($a2)
    sb $t0, 0x2A($a2)
2:
    lbu $v1, 0x2A($a2)
    b 9f
     li $at, 0x4
3:
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x3
    bne $t1, $at, 4f
     lui $t3, %hi(current_task)
    li $t2, 0x2
    sb $t2, 0x2A($a2)
4:
    lw $t3, %lo(current_task)($t3)
    li $at, 0x9
    lw $t4, 0x20($t3)
    li $t5, 0x4
    bne $t4, $at, 5f
     nop
    sb $t5, 0x2A($a2)
5:
    lbu $v1, 0x2A($a2)
    b 9f
     li $at, 0x4
6:
    lh $t6, 0x28($a2)
    li $t9, 0x3
    addiu $t7, $t6, -0x40
    sh $t7, 0x28($a2)
    lh $t8, 0x28($a2)
    nop
    bgtz $t8, 7f
     nop
    sh $zero, 0x28($a2)
    sb $t9, 0x2A($a2)
7:
    lbu $v1, 0x2A($a2)
    b 9f
     li $at, 0x4
8:
    sb $t0, 0x2A($a2)
    andi $v1, $t0, 0xFF
    li $at, 0x4
9:
    bne $v1, $at, 10f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    jal BoardMenuPartEnded
     li $a0, 0x5
    b 11f
     lw $ra, 0x14($sp)
10:
    lui $a1, %hi(BoardStatsDraw)
    addiu $a1, $a1, %lo(BoardStatsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
11:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80026B88 BoardStatsInit
# WHAT IT DOES: Starts the marks, clear, at their places.
# HOW: Players 2 and 3 have theirs in the right half.
# Entry: the object. Exit: nothing.
.section .text.BoardStatsInit, "ax", @progbits
.globl BoardStatsInit
BoardStatsInit:
    lui $t0, %hi(player_count)
    addiu $t0, $t0, %lo(player_count)
    lbu $v0, 0x0($t0)
    addiu $sp, $sp, -0x18
    slti $at, $v0, 0x3
    sw $ra, 0x14($sp)
    beq $at, $zero, 1f
     move $a3, $a0
    b 2f
     addiu $a1, $v0, -0x1
1:
    li $a1, 0x2
2:
    blez $v0, 4f
     move $v1, $zero
    sll $t6, $a1, 3
    lui $t7, %hi(board_marks_places)
    addiu $t7, $t7, %lo(board_marks_places)
    addu $a2, $t6, $t7
    li $a1, 0x8C
    move $a0, $a3
    slti $t3, $v1, 0x2
3:
    xori $t3, $t3, 0x1
    multu $t3, $a1
    andi $t9, $v1, 0x1
    sll $t1, $t9, 2
    addu $v0, $a2, $t1
    lh $t2, 0x0($v0)
    addiu $v1, $v1, 0x1
    addiu $a0, $a0, 0x2
    mflo $t4
    addu $t5, $t2, $t4
    sh $t5, 0x16($a0)
    lh $t6, 0x2($v0)
    nop
    sh $t6, 0x1E($a0)
    lbu $t7, 0x0($t0)
    nop
    slt $at, $v1, $t7
    bne $at, $zero, 3b
     slti $t3, $v1, 0x2
4:
    lui $a1, %hi(BoardStatsUpdate)
    sh $zero, 0x28($a3)
    sb $zero, 0x2A($a3)
    addiu $a1, $a1, %lo(BoardStatsUpdate)
    jal ObjectSetUpdate
     move $a0, $a3
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
