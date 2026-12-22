# The panel with a course's five best results, and the START GAME sign below
# it.

.set noreorder
.set noat
.set nomacro

# @routine 800227D8 RecordPanelDraw
# WHAT IT DOES: Draws the five places; with one player also each place's result
#   and who made it: the time, the snowmen hit, or the points for tricks.
# HOW: The entry under the cursor is turned into a course through a table that
#   fits the menu. The first three places have another colour. Points are
#   written from the last digit on.
# Entry: the panel. Exit: nothing.
.section .text.RecordPanelDraw, "ax", @progbits
.globl RecordPanelDraw
RecordPanelDraw:
    addiu $sp, $sp, -0xA0
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    sw $s3, 0x34($sp)
    li $at, 0x2
    move $s3, $a0
    sw $ra, 0x4C($sp)
    sw $fp, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    bne $t6, $at, 1f
     sw $s0, 0x28($sp)
    lui $t7, %hi(extra_courses)
    lbu $t7, %lo(extra_courses)($t7)
    lui $t9, %hi(course_lists)
    sll $t8, $t7, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 2
    subu $t8, $t8, $t7
    sll $t8, $t8, 1
    addiu $t9, $t9, %lo(course_lists)
    addu $t0, $t8, $t9
    b 3f
     sw $t0, 0x7C($sp)
1:
    lui $t1, %hi(skill_game)
    lbu $t1, %lo(skill_game)($t1)
    lui $t3, %hi(trick_course_list)
    slti $at, $t1, 0x2
    beq $at, $zero, 2f
     addiu $t3, $t3, %lo(trick_course_list)
    lui $t2, %hi(skill_course_list)
    addiu $t2, $t2, %lo(skill_course_list)
    b 3f
     sw $t2, 0x7C($sp)
2:
    sw $t3, 0x7C($sp)
3:
    lui $fp, %hi(loaded_blocks)
    addiu $fp, $fp, %lo(loaded_blocks)
    move $s7, $zero
    move $s5, $zero
    li $s6, 0xA
4:
    slti $at, $s7, 0x3
    beq $at, $zero, 5f
     li $t5, 0x4
    li $t4, 0x6
    b 6f
     sb $t4, 0x6D($sp)
5:
    sb $t5, 0x6D($sp)
6:
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lh $t6, 0x1A($s3)
    lh $a0, 0x18($s3)
    addiu $a3, $s7, 0x77
    addu $a1, $t6, $s5
    sll $t7, $a1, 16
    andi $t9, $a3, 0xFFFF
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    move $a3, $t9
    sra $a1, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lui $t2, %hi(player_count)
    lbu $t2, %lo(player_count)($t2)
    li $at, 0x1
    bne $t2, $at, 28f
     lui $t3, %hi(menu_mode)
    lbu $t3, %lo(menu_mode)($t3)
    li $at, 0x2
    beq $t3, $at, 25f
     lui $v0, %hi(skill_game)
    lbu $v0, %lo(skill_game)($v0)
    li $at, 0x1
    bne $v0, $zero, 9f
     nop
    slti $at, $s7, 0x3
    beq $at, $zero, 7f
     sll $v0, $s7, 2
    li $t4, 0xC
    b 8f
     sb $t4, 0x6D($sp)
7:
    li $t5, 0xD
    sb $t5, 0x6D($sp)
8:
    lui $t7, %hi(course)
    lh $t7, %lo(course)($t7)
    lw $t6, 0x7C($sp)
    sll $t8, $t7, 1
    addu $t9, $t6, $t8
    lh $t0, 0x0($t9)
    lh $a1, 0x18($s3)
    sll $t1, $t0, 2
    addu $t1, $t1, $t0
    sll $t1, $t1, 2
    lh $t5, 0x1A($s3)
    addu $t2, $t1, $v0
    lui $t4, %hi(save_records)
    addiu $t4, $t4, %lo(save_records)
    addiu $t3, $t2, 0x156
    lbu $a3, 0x6D($sp)
    addu $a0, $t3, $t4
    addiu $a1, $a1, 0x14
    jal RecordTimeDraw
     addu $a2, $t5, $s5
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lui $t2, %hi(course)
    lh $t2, %lo(course)($t2)
    lh $a0, 0x18($s3)
    lw $t1, 0x7C($sp)
    sll $t3, $t2, 1
    addiu $a0, $a0, 0x54
    addu $t4, $t1, $t3
    lh $t5, 0x0($t4)
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sll $t7, $t5, 2
    addu $t7, $t7, $t5
    lh $t8, 0x1A($s3)
    addu $t6, $t7, $s7
    lui $a3, %hi(save_records+0x78A0)
    addu $a3, $a3, $t6
    lbu $a3, %lo(save_records+0x78A0)($a3)
    addu $a1, $t8, $s5
    sll $t9, $a1, 16
    andi $t8, $a3, 0x7
    addiu $a3, $t8, 0x51
    sra $a1, $t9, 16
    andi $t9, $a3, 0xFFFF
    li $t2, 0x20
    li $t0, 0x20
    sw $t0, 0x10($sp)
    sw $t2, 0x14($sp)
    move $a3, $t9
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    lh $a0, 0x18($s3)
    lw $t6, 0x7C($sp)
    sll $t9, $t8, 1
    addiu $a0, $a0, 0x65
    addu $t0, $t6, $t9
    lh $t2, 0x0($t0)
    sll $t1, $a0, 16
    sra $a0, $t1, 16
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    lh $t4, 0x1A($s3)
    addu $t3, $t1, $s7
    lui $a3, %hi(save_records+0x78A0)
    addu $a3, $a3, $t3
    lbu $a3, %lo(save_records+0x78A0)($a3)
    addu $a1, $t4, $s5
    sll $t5, $a1, 16
    sra $t4, $a3, 3
    addiu $a3, $t4, 0x7C
    sra $a1, $t5, 16
    andi $t5, $a3, 0xFFFF
    li $t8, 0x20
    li $t7, 0x20
    sw $t7, 0x10($sp)
    sw $t8, 0x14($sp)
    move $a3, $t5
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    b 29f
     addiu $s7, $s7, 0x1
9:
    bne $v0, $at, 17f
     sll $t0, $s7, 1
    slti $at, $s7, 0x3
    beq $at, $zero, 10f
     lui $t9, %hi(course)
    b 11f
     li $s4, 0xC
10:
    li $s4, 0xD
11:
    lh $t9, %lo(course)($t9)
    lw $t6, 0x7C($sp)
    sll $t0, $t9, 1
    addu $v0, $t6, $t0
    lh $t2, 0x0($v0)
    lui $t4, %hi(save_records+0x7832)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    addu $t3, $t1, $s7
    addu $t4, $t4, $t3
    lbu $t4, %lo(save_records+0x7832)($t4)
    nop
    div $zero, $t4, $s6
    bne $s6, $zero, 12f
     nop
    break 7
12:
    li $at, -0x1
    bne $s6, $at, 13f
     lui $at, 0x8000                      # 0x80000000
    bne $t4, $at, 13f
     nop
    break 6
13:
    mflo $t5
    andi $t7, $t5, 0xFFFF
    beq $t7, $zero, 14f
     sh $t5, 0x70($sp)
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $t6, 0x1A($s3)
    lhu $a3, 0x70($sp)
    addiu $a0, $a0, 0x18
    addu $a1, $t6, $s5
    addiu $a3, $a3, 0x2B
    andi $t1, $a3, 0xFFFF
    sll $t0, $a1, 16
    sll $t8, $a0, 16
    li $t3, 0x20
    li $t4, 0x20
    addiu $t5, $s4, 0x1
    sw $t5, 0x1C($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a0, $t8, 16
    sra $a1, $t0, 16
    move $a3, $t1
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lui $t8, %hi(course)
    lh $t8, %lo(course)($t8)
    lw $t7, 0x7C($sp)
    sll $t9, $t8, 1
    addu $v0, $t7, $t9
14:
    lh $t6, 0x0($v0)
    lui $t1, %hi(save_records+0x7832)
    sll $t0, $t6, 2
    addu $t0, $t0, $t6
    addu $t2, $t0, $s7
    addu $t1, $t1, $t2
    lbu $t1, %lo(save_records+0x7832)($t1)
    addiu $s2, $s4, 0x1
    div $zero, $t1, $s6
    andi $t4, $s2, 0xFF
    lh $a0, 0x3E($fp)
    bne $s6, $zero, 15f
     nop
    break 7
15:
    li $at, -0x1
    bne $s6, $at, 16f
     lui $at, 0x8000                      # 0x80000000
    bne $t1, $at, 16f
     nop
    break 6
16:
    move $s2, $t4
    mfhi $t3
    sh $t3, 0x72($sp)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s3)
    lh $t7, 0x1A($s3)
    lhu $a3, 0x72($sp)
    addiu $a0, $a0, 0x20
    addu $a1, $t7, $s5
    addiu $a3, $a3, 0x2B
    andi $t0, $a3, 0xFFFF
    sll $t9, $a1, 16
    sll $t5, $a0, 16
    li $t2, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t5, 16
    sra $a1, $t9, 16
    move $a3, $t0
    sw $s2, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lh $t5, 0x1A($s3)
    lh $a0, 0x18($s3)
    addu $a1, $t5, $s5
    addiu $a1, $a1, 0x8
    addiu $a0, $a0, 0x28
    sll $t3, $a0, 16
    sll $t8, $a1, 16
    lui $a2, %hi(D_800E0B90)
    lbu $a3, 0x6D($sp)
    li $t9, 0x100
    sw $t9, 0x10($sp)
    addiu $a2, $a2, %lo(D_800E0B90)
    sra $a1, $t8, 16
    jal AsciiTextDraw
     sra $a0, $t3, 16
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lui $t5, %hi(course)
    lh $t5, %lo(course)($t5)
    lh $a0, 0x18($s3)
    lw $t4, 0x7C($sp)
    sll $t8, $t5, 1
    addiu $a0, $a0, 0x48
    addu $t7, $t4, $t8
    lh $t9, 0x0($t7)
    sll $t6, $a0, 16
    sra $a0, $t6, 16
    sll $t6, $t9, 2
    addu $t6, $t6, $t9
    lh $t2, 0x1A($s3)
    addu $t0, $t6, $s7
    lui $a3, %hi(save_records+0x7869)
    addu $a3, $a3, $t0
    lbu $a3, %lo(save_records+0x7869)($a3)
    addu $a1, $t2, $s5
    sll $t1, $a1, 16
    andi $t2, $a3, 0x7
    addiu $a3, $t2, 0x51
    sra $a1, $t1, 16
    andi $t1, $a3, 0xFFFF
    li $t5, 0x20
    li $t3, 0x20
    sw $t3, 0x10($sp)
    sw $t5, 0x14($sp)
    move $a3, $t1
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lui $t2, %hi(course)
    lh $t2, %lo(course)($t2)
    lh $a0, 0x18($s3)
    lw $t0, 0x7C($sp)
    sll $t1, $t2, 1
    addiu $a0, $a0, 0x60
    addu $t3, $t0, $t1
    lh $t5, 0x0($t3)
    sll $t4, $a0, 16
    sra $a0, $t4, 16
    sll $t4, $t5, 2
    addu $t4, $t4, $t5
    lh $t7, 0x1A($s3)
    addu $t8, $t4, $s7
    lui $a3, %hi(save_records+0x7869)
    addu $a3, $a3, $t8
    lbu $a3, %lo(save_records+0x7869)($a3)
    addu $a1, $t7, $s5
    sll $t9, $a1, 16
    sra $t7, $a3, 3
    addiu $a3, $t7, 0x7C
    sra $a1, $t9, 16
    andi $t9, $a3, 0xFFFF
    li $t2, 0x20
    li $t6, 0x20
    sw $t6, 0x10($sp)
    sw $t2, 0x14($sp)
    move $a3, $t9
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    b 29f
     addiu $s7, $s7, 0x1
17:
    lui $t1, %hi(save_records)
    addiu $t1, $t1, %lo(save_records)
    addu $t3, $s7, $t1
    slti $at, $s7, 0x3
    sw $t3, 0x54($sp)
    beq $at, $zero, 18f
     addu $v0, $t0, $t1
    b 19f
     li $s4, 0xC
18:
    li $s4, 0xD
19:
    addiu $s2, $s4, 0x1
    andi $t5, $s2, 0xFF
    lhu $s0, 0x779C($v0)
    move $s2, $t5
    move $s1, $zero
20:
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    div $zero, $s0, $s6
    lh $t4, 0x18($s3)
    lh $t9, 0x1A($s3)
    subu $a0, $t4, $s1
    addiu $a0, $a0, 0x38
    addu $a1, $t9, $s5
    sll $t6, $a1, 16
    sll $t8, $a0, 16
    sra $t7, $t8, 16
    sra $t2, $t6, 16
    li $t1, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t1, 0x10($sp)
    move $a1, $t2
    move $a0, $t7
    sw $s2, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    bne $s6, $zero, 21f
     nop
    break 7
21:
    li $at, -0x1
    bne $s6, $at, 22f
     lui $at, 0x8000                      # 0x80000000
    bne $s0, $at, 22f
     nop
    break 6
22:
    mfhi $a3
    addiu $a3, $a3, 0x2B
    andi $t0, $a3, 0xFFFF
    jal SheetSpriteDraw
     move $a3, $t0
    div $zero, $s0, $s6
    addiu $s1, $s1, 0x8
    bne $s6, $zero, 23f
     nop
    break 7
23:
    li $at, -0x1
    bne $s6, $at, 24f
     lui $at, 0x8000                      # 0x80000000
    bne $s0, $at, 24f
     nop
    break 6
24:
    mflo $s0
    bne $s0, $zero, 20b
     nop
    lh $t8, 0x1A($s3)
    lh $a0, 0x18($s3)
    addu $a1, $t8, $s5
    addiu $a1, $a1, 0x8
    addiu $a0, $a0, 0x40
    sll $t5, $a0, 16
    sll $t7, $a1, 16
    lui $a2, %hi(D_800E0B94)
    lbu $a3, 0x6D($sp)
    li $t6, 0x100
    sw $t6, 0x10($sp)
    addiu $a2, $a2, %lo(D_800E0B94)
    sra $a1, $t7, 16
    jal AsciiTextDraw
     sra $a0, $t5, 16
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lw $t4, 0x54($sp)
    lh $a0, 0x18($s3)
    lbu $a3, 0x77E7($t4)
    lh $t1, 0x1A($s3)
    andi $t8, $a3, 0x7
    addiu $a3, $t8, 0x51
    addiu $a0, $a0, 0x4C
    addu $a1, $t1, $s5
    sll $t3, $a1, 16
    sll $t2, $a0, 16
    andi $t7, $a3, 0xFFFF
    li $t9, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a3, $t7
    sra $a0, $t2, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lw $t4, 0x54($sp)
    lh $a0, 0x18($s3)
    lbu $a3, 0x77E7($t4)
    lh $t1, 0x1A($s3)
    sra $t8, $a3, 3
    addiu $a3, $t8, 0x7C
    addiu $a0, $a0, 0x60
    addu $a1, $t1, $s5
    sll $t3, $a1, 16
    sll $t2, $a0, 16
    andi $t7, $a3, 0xFFFF
    li $t9, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a3, $t7
    sra $a0, $t2, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    b 29f
     addiu $s7, $s7, 0x1
25:
    slti $at, $s7, 0x3
    beq $at, $zero, 26f
     sll $v0, $s7, 2
    li $t2, 0xC
    b 27f
     sb $t2, 0x6D($sp)
26:
    li $t0, 0xD
    sb $t0, 0x6D($sp)
27:
    lui $t3, %hi(course)
    lh $t3, %lo(course)($t3)
    lw $t1, 0x7C($sp)
    sll $t5, $t3, 1
    addu $t4, $t1, $t5
    lh $t8, 0x0($t4)
    lh $a1, 0x18($s3)
    sll $t7, $t8, 2
    addu $t7, $t7, $t8
    sll $t7, $t7, 2
    lh $t0, 0x1A($s3)
    addu $t9, $t7, $v0
    lui $t2, %hi(save_records)
    addiu $t2, $t2, %lo(save_records)
    addiu $t6, $t9, 0x4E
    lbu $a3, 0x6D($sp)
    addu $a0, $t6, $t2
    addiu $a1, $a1, 0x14
    jal RecordTimeDraw
     addu $a2, $t0, $s5
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lui $t9, %hi(course)
    lh $t9, %lo(course)($t9)
    lh $a0, 0x18($s3)
    lw $t7, 0x7C($sp)
    sll $t6, $t9, 1
    addiu $a0, $a0, 0x54
    addu $t2, $t7, $t6
    lh $t0, 0x0($t2)
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    sll $t3, $t0, 2
    addu $t3, $t3, $t0
    lh $t5, 0x1A($s3)
    addu $t1, $t3, $s7
    lui $a3, %hi(save_records+0x77FB)
    addu $a3, $a3, $t1
    lbu $a3, %lo(save_records+0x77FB)($a3)
    addu $a1, $t5, $s5
    sll $t4, $a1, 16
    andi $t5, $a3, 0x7
    addiu $a3, $t5, 0x51
    sra $a1, $t4, 16
    andi $t4, $a3, 0xFFFF
    li $t9, 0x20
    li $t8, 0x20
    sw $t8, 0x10($sp)
    sw $t9, 0x14($sp)
    move $a3, $t4
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
    lh $a0, 0x3E($fp)
    jal MemoryAddress
     nop
    lui $t5, %hi(course)
    lh $t5, %lo(course)($t5)
    lh $a0, 0x18($s3)
    lw $t1, 0x7C($sp)
    sll $t4, $t5, 1
    addiu $a0, $a0, 0x65
    addu $t8, $t1, $t4
    lh $t9, 0x0($t8)
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    sll $t7, $t9, 2
    addu $t7, $t7, $t9
    lh $t2, 0x1A($s3)
    addu $t6, $t7, $s7
    lui $a3, %hi(save_records+0x77FB)
    addu $a3, $a3, $t6
    lbu $a3, %lo(save_records+0x77FB)($a3)
    addu $a1, $t2, $s5
    sll $t0, $a1, 16
    sra $t2, $a3, 3
    addiu $a3, $t2, 0x7C
    sra $a1, $t0, 16
    andi $t0, $a3, 0xFFFF
    li $t5, 0x20
    li $t3, 0x20
    sw $t3, 0x10($sp)
    sw $t5, 0x14($sp)
    move $a3, $t0
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
28:
    addiu $s7, $s7, 0x1
29:
    li $at, 0x5
    bne $s7, $at, 4b
     addiu $s5, $s5, 0x14
    lw $ra, 0x4C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    lw $s5, 0x3C($sp)
    lw $s6, 0x40($sp)
    lw $s7, 0x44($sp)
    lw $fp, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0xA0

# @routine 80023198 RecordPanelUpdate
# WHAT IT DOES: Moves the panel in from the left and out again.
# HOW: It stops two dots further left when it shows times. When it is out the
#   menu's step in the first rider's menu_stage becomes 4.
# Entry: the panel. Exit: nothing; the panel is freed at the end.
# @table 800E0D6C RecordPanelUpdate_table
.section .text.RecordPanelUpdate, "ax", @progbits
.globl RecordPanelUpdate
RecordPanelUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lbu $v0, 0x1C($a0)
    move $a2, $a0
    sltiu $at, $v0, 0x5
    beq $at, $zero, 10f
     sll $t6, $v0, 2
    lui $at, %hi(RecordPanelUpdate_table)
    addu $at, $at, $t6
    lw $t6, %lo(RecordPanelUpdate_table)($at)
    nop
    jr $t6
     nop
1:
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    lui $v1, %hi(skill_game)
    lbu $v1, %lo(skill_game)($v1)
    li $at, 0x2
    beq $v0, $at, 2f
     li $t0, 0x1
    li $at, 0x1
    bne $v0, $at, 3f
     li $v0, -0x88
    bne $v1, $zero, 3f
     li $v0, -0x88
2:
    b 3f
     li $v0, -0x8A
    li $v0, -0x88
3:
    lh $t7, 0x18($a2)
    nop
    addiu $t8, $t7, 0x20
    sh $t8, 0x18($a2)
    lh $t9, 0x18($a2)
    nop
    slt $at, $t9, $v0
    bne $at, $zero, 4f
     nop
    sh $v0, 0x18($a2)
    sb $t0, 0x1C($a2)
4:
    lbu $v0, 0x1C($a2)
    b 11f
     li $at, 0x4
5:
    lui $v1, %hi(riders+0x8)
    lbu $v1, %lo(riders+0x8)($v1)
    li $at, 0x3
    beq $v1, $at, 6f
     li $t1, 0x2
    li $at, 0x7
    bne $v1, $at, 11f
     li $at, 0x4
6:
    sb $t1, 0x1C($a2)
    b 10f
     andi $v0, $t1, 0xFF
7:
    lh $t2, 0x18($a2)
    li $t5, -0xF0
    addiu $t3, $t2, -0x20
    sh $t3, 0x18($a2)
    lh $t4, 0x18($a2)
    li $t6, 0x3
    slti $at, $t4, -0xEF
    beq $at, $zero, 8f
     nop
    sh $t5, 0x18($a2)
    sb $t6, 0x1C($a2)
8:
    lbu $v0, 0x1C($a2)
    b 11f
     li $at, 0x4
9:
    li $t7, 0x4
    sb $t7, 0x1C($a2)
    andi $v0, $t7, 0xFF
10:
    li $at, 0x4
11:
    bne $v0, $at, 12f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    li $t8, 0x4
    lui $at, %hi(riders+0x8)
    b 13f
     sb $t8, %lo(riders+0x8)($at)
12:
    lui $a1, %hi(RecordPanelDraw)
    addiu $a1, $a1, %lo(RecordPanelDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
13:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.RecordPanelUpdate_table, "a", @progbits
RecordPanelUpdate_table:
    .word 1b
    .word 5b
    .word 7b
    .word 9b
    .word 10b

# @routine 800232F4 RecordPanelInit
# WHAT IT DOES: Starts the panel of results, out at the left.
# HOW: Sets its place and hands it to RecordPanelUpdate.
# Entry: the object. Exit: nothing.
.section .text.RecordPanelInit, "ax", @progbits
.globl RecordPanelInit
RecordPanelInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0xF0
    li $t7, -0x40
    lui $a1, %hi(RecordPanelUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1C($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(RecordPanelUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8002332C StartSignDraw
# WHAT IT DOES: Draws the START GAME sign and, once it stands, its text and the
#   button beside it.
# HOW: The button goes up and down with the sign's tick.
# Entry: the sign. Exit: nothing.
.section .text.StartSignDraw, "ax", @progbits
.globl StartSignDraw
StartSignDraw:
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
     li $a3, 0x28
    lbu $t8, 0x1E($s0)
    lui $a2, %hi(start_game_text)
    blez $t8, 1f
     addiu $a2, $a2, %lo(start_game_text)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x4
    addiu $a1, $a1, 0x4
    sll $t1, $a1, 16
    sll $t9, $a0, 16
    li $t3, 0x100
    sw $t3, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t1, 16
    sw $zero, 0x14($sp)
    jal TextDrawColour
     li $a3, 0x1
    lui $a0, %hi(loaded_blocks+0x48)
    lh $a0, %lo(loaded_blocks+0x48)($a0)
    jal MemoryAddress
     nop
    lbu $a3, 0x1F($s0)
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    slti $t8, $a3, 0x8
    xori $t8, $t8, 0x1
    addiu $a3, $t8, 0x5
    addiu $a0, $a0, 0x64
    addiu $a1, $a1, 0x4
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    andi $t9, $a3, 0xFFFF
    li $t0, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t0, 0x10($sp)
    move $a3, $t9
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     move $a2, $v0
1:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80023434 StartSignUpdate
# WHAT IT DOES: Runs the START GAME sign: in from the left, waiting, out.
# HOW: Its state and tick are shared with the menu through course_menu; when the
#   menu changed the state there, the sign takes both over first.
# Entry: the sign. Exit: nothing; course_menu is brought up to date, and menu_object_b is
#   cleared when the sign is freed.
# @table 800E0D80 StartSignUpdate_table
.section .text.StartSignUpdate, "ax", @progbits
.globl StartSignUpdate
StartSignUpdate:
    addiu $sp, $sp, -0x18
    lui $a3, %hi(course_menu)
    addiu $a3, $a3, %lo(course_menu)
    sw $ra, 0x14($sp)
    lbu $v0, 0x1E($a0)
    lbu $a1, 0x1($a3)
    move $a2, $a0
    beq $v0, $a1, 1f
     move $v1, $v0
    sb $a1, 0x1E($a0)
    lbu $t6, 0x7($a3)
    andi $v0, $a1, 0xFF
    move $v1, $v0
    sb $t6, 0x1F($a0)
1:
    sltiu $at, $v1, 0x6
    beq $at, $zero, 12f
     sll $t7, $v1, 2
    lui $at, %hi(StartSignUpdate_table)
    addu $at, $at, $t7
    lw $t7, %lo(StartSignUpdate_table)($at)
    nop
    jr $t7
     nop
2:
    lh $t8, 0x18($a2)
    li $t1, -0x88
    addiu $t9, $t8, 0x20
    sh $t9, 0x18($a2)
    lh $t0, 0x18($a2)
    li $t2, 0x2
    slti $at, $t0, -0x88
    bne $at, $zero, 3f
     nop
    sh $t1, 0x18($a2)
    sb $t2, 0x1E($a2)
3:
    lbu $v0, 0x1E($a2)
    b 12f
     nop
4:
    lbu $t3, 0x1F($a2)
    lui $t6, %hi(riders+0x8)
    addiu $t4, $t3, 0x1
    andi $t5, $t4, 0xF
    sb $t5, 0x1F($a2)
    lbu $t6, %lo(riders+0x8)($t6)
    li $at, 0x3
    bne $t6, $at, 5f
     li $t7, 0x5
    sb $t7, 0x1E($a2)
5:
    lbu $v0, 0x1E($a2)
    b 12f
     nop
6:
    lbu $v0, 0x1E($a2)
    b 12f
     sb $zero, 0x1F($a2)
7:
    lbu $t8, 0x1F($a2)
    lui $v0, %hi(riders+0x8)
    addiu $t9, $t8, 0x1
    sb $t9, 0x1F($a2)
    lbu $v0, %lo(riders+0x8)($v0)
    li $at, 0x3
    beq $v0, $at, 8f
     li $t0, 0x5
    li $at, 0x7
    bne $v0, $at, 9f
     nop
8:
    sb $t0, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 12f
     nop
10:
    lh $t1, 0x18($a2)
    li $t4, 0x6
    addiu $t2, $t1, -0x20
    sh $t2, 0x18($a2)
    lh $t3, 0x18($a2)
    nop
    slti $at, $t3, -0x107
    beq $at, $zero, 11f
     nop
    sb $t4, 0x1E($a2)
11:
    lbu $v0, 0x1E($a2)
    nop
12:
    lui $at, %hi(course_menu+0x1)
    sb $v0, %lo(course_menu+0x1)($at)
    lbu $t5, 0x1F($a2)
    lui $at, %hi(course_menu+0x7)
    sb $t5, %lo(course_menu+0x7)($at)
    lbu $t6, 0x1E($a2)
    li $at, 0x6
    bne $t6, $at, 13f
     nop
    jal ObjectFree
     move $a0, $a2
    lui $a3, %hi(course_menu)
    lui $at, %hi(menu_object_b)
    addiu $a3, $a3, %lo(course_menu)
    sw $zero, %lo(menu_object_b)($at)
    sb $zero, 0x1($a3)
    b 14f
     sb $zero, 0x7($a3)
13:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(StartSignDraw)
    addiu $a1, $a1, %lo(StartSignDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
14:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.StartSignUpdate_table, "a", @progbits
StartSignUpdate_table:
    .word 2b
    .word 12b
    .word 4b
    .word 6b
    .word 7b
    .word 10b

# @routine 800235E0 StartSignInit
# WHAT IT DOES: Starts the START GAME sign, out at the left.
# HOW: Sets its place and hands it to StartSignUpdate.
# Entry: the object. Exit: nothing.
.section .text.StartSignInit, "ax", @progbits
.globl StartSignInit
StartSignInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x108
    li $t7, 0x28
    lui $a1, %hi(StartSignUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(StartSignUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80023618 RecordTimeDraw
# WHAT IT DOES: Writes a time as minutes, seconds and hundredths.
# HOW: Each part is printed in two digits and drawn digit by digit, eight dots
#   apart. The mark after the minutes takes six dots where the panel is narrow.
# Entry: the time, its place, the digits' colour. Exit: nothing.
.section .text.RecordTimeDraw, "ax", @progbits
.globl RecordTimeDraw
RecordTimeDraw:
    addiu $sp, $sp, -0xB0
    sw $a0, 0xB0($sp)
    lw $t6, 0xB0($sp)
    sw $s2, 0x24($sp)
    sw $s1, 0x20($sp)
    move $s1, $a1
    move $s2, $a2
    sw $ra, 0x34($sp)
    sw $s5, 0x30($sp)
    sw $s4, 0x2C($sp)
    sw $s3, 0x28($sp)
    sw $s0, 0x1C($sp)
    lui $a1, %hi(D_800E0B98)
    lb $a2, 0x0($t6)
    move $s3, $a3
    addiu $a1, $a1, %lo(D_800E0B98)
    jal sprintf
     addiu $a0, $sp, 0x48
    sll $s4, $s2, 16
    andi $s5, $s3, 0xFFFF
    lui $s3, %hi(loaded_blocks)
    sra $t7, $s4, 16
    move $s4, $t7
    addiu $s3, $s3, %lo(loaded_blocks)
    addiu $s2, $sp, 0x4A
    addiu $s0, $sp, 0x48
1:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s4, 16
    addiu $a3, $a3, -0x5
    andi $t0, $a3, 0xFFFF
    sra $t9, $a1, 16
    sra $t8, $a0, 16
    move $a0, $t8
    move $a1, $t9
    move $a3, $t0
    sw $s5, 0x10($sp)
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s4, 16
    sra $t2, $a1, 16
    sra $t1, $a0, 16
    move $a0, $t1
    move $a1, $t2
    move $a2, $v0
    li $a3, 0x36
    jal SpriteDrawRecoloured
     sw $s5, 0x10($sp)
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    li $at, 0x2
    beq $v0, $at, 2f
     addiu $a0, $sp, 0x48
    li $at, 0x1
    bne $v0, $at, 3f
     lui $t3, %hi(skill_game)
    lbu $t3, %lo(skill_game)($t3)
    nop
    bne $t3, $zero, 3f
     nop
2:
    b 4f
     addiu $s1, $s1, 0x6
3:
    addiu $s1, $s1, 0x8
4:
    lw $t4, 0xB0($sp)
    lui $a1, %hi(D_800E0BA0)
    lb $a2, 0x1($t4)
    jal sprintf
     addiu $a1, $a1, %lo(D_800E0BA0)
    addiu $s0, $sp, 0x48
    addiu $s2, $sp, 0x4A
5:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s4, 16
    addiu $a3, $a3, -0x5
    andi $t7, $a3, 0xFFFF
    sra $t6, $a1, 16
    sra $t5, $a0, 16
    move $a0, $t5
    move $a1, $t6
    move $a3, $t7
    sw $s5, 0x10($sp)
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    sltu $at, $s0, $s2
    bne $at, $zero, 5b
     addiu $s1, $s1, 0x8
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s4, 16
    sra $t9, $a1, 16
    sra $t8, $a0, 16
    move $a0, $t8
    move $a1, $t9
    move $a2, $v0
    li $a3, 0x35
    jal SpriteDrawRecoloured
     sw $s5, 0x10($sp)
    lw $t0, 0xB0($sp)
    lui $a1, %hi(D_800E0BA8)
    lh $a2, 0x2($t0)
    addiu $s1, $s1, 0x8
    sra $t1, $a2, 8
    move $a2, $t1
    addiu $a1, $a1, %lo(D_800E0BA8)
    jal sprintf
     addiu $a0, $sp, 0x48
    addiu $s0, $sp, 0x48
    addiu $s2, $sp, 0x4A
6:
    lh $a0, 0x3E($s3)
    jal MemoryAddress
     nop
    lbu $a3, 0x0($s0)
    sll $a0, $s1, 16
    sll $a1, $s4, 16
    addiu $a3, $a3, -0x5
    andi $t4, $a3, 0xFFFF
    sra $t3, $a1, 16
    sra $t2, $a0, 16
    move $a0, $t2
    move $a1, $t3
    move $a3, $t4
    sw $s5, 0x10($sp)
    jal SpriteDrawRecoloured
     move $a2, $v0
    addiu $s0, $s0, 0x1
    bne $s0, $s2, 6b
     addiu $s1, $s1, 0x8
    lw $ra, 0x34($sp)
    lw $s0, 0x1C($sp)
    lw $s1, 0x20($sp)
    lw $s2, 0x24($sp)
    lw $s3, 0x28($sp)
    lw $s4, 0x2C($sp)
    lw $s5, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0xB0
