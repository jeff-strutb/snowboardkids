# The best runs the game keeps, one per course: a run's inputs are packed into
# the save's image and unpacked from it again. The nine packed runs lie end to
# end, each only as long as it came out.

.set noreorder
.set noat
.set nomacro

# @routine 80040C80 BestRunPack
# WHAT IT DOES: Packs bytes into 16-bit words by naming repeats.
# HOW: The first word is the size. At each place tries every distance back up to
#   WINDOW - 1 for the longest repeat, up to 63 bytes. A repeat becomes its length
#   in the top six bits and its distance below; anything else is one byte as it
#   is, whose top bits are 0.
# Entry: in, size, out. Exit: how many words came out, -1 when 0x1000 are not
#   enough.
.section .text.BestRunPack, "ax", @progbits
.globl BestRunPack
BestRunPack:
    addiu $sp, $sp, -0x10
    sw $s0, 0x8($sp)
    sw $s1, 0xC($sp)
    move $s0, $a0
    move $v0, $zero
    sh $a1, 0x0($a2)
    li $v1, 0x1
    move $a3, $a1
    move $t0, $zero
    move $t1, $zero
    li $t2, 0x1
    addiu $t5, $a2, 0x2
1:
    slti $at, $a3, 0x40
    bne $at, $zero, 2f
     move $a0, $a3
    li $a0, 0x3F
2:
    addiu $a2, $v0, -0x1
3:
    bltz $a2, 7f
     move $a3, $zero
    blez $a0, 5f
     move $t3, $zero
    addu $t4, $s0, $v0
    addu $s1, $a2, $s0
4:
    lbu $t6, 0x0($t4)
    lbu $t7, 0x0($s1)
    addiu $t3, $t3, 0x1
    bne $t6, $t7, 5f
     addiu $t4, $t4, 0x1
    addiu $s1, $s1, 0x1
    bne $t3, $a0, 4b
     addiu $a3, $a3, 0x1
5:
    slt $at, $t1, $a3
    beq $at, $zero, 6f
     nop
    move $t0, $t2
    move $t1, $a3
6:
    addiu $t2, $t2, 0x1
    slti $at, $t2, 0x400
    bne $at, $zero, 3b
     addiu $a2, $a2, -0x1
7:
    bgtz $t1, 8f
     li $t2, 0x1
    addu $t8, $s0, $v0
    lbu $t9, 0x0($t8)
    addiu $v1, $v1, 0x1
    addiu $t5, $t5, 0x2
    addiu $v0, $v0, 0x1
    b 9f
     sh $t9, -0x2($t5)
8:
    sll $t6, $t1, 10
    or $t7, $t6, $t0
    sh $t7, 0x0($t5)
    addiu $v1, $v1, 0x1
    addiu $t5, $t5, 0x2
    addu $v0, $v0, $t1
9:
    beq $a1, $v0, 11f
     slti $at, $v1, 0x1000
    bne $at, $zero, 10f
     subu $a3, $a1, $v0
    b 12f
     li $v0, -0x1
10:
    move $t0, $zero
    b 1b
     move $t1, $zero
11:
    move $v0, $v1
12:
    lw $s0, 0x8($sp)
    lw $s1, 0xC($sp)
    jr $ra
     addiu $sp, $sp, 0x10

# @routine 80040D94 BestRunKeep
# WHAT IT DOES: Keeps the run just made as the course's best in the save's image.
# HOW: Lays the run's inputs out by frame without button 0x40 and packs them. Counts
#   the room all nine runs would take, a course without a run or with a short one
#   at its share, and gives up when it is too much. Then copies the old data
#   aside and writes the nine runs again end to end, the new one in its
#   course's place. The copy takes all of run_data.
# Entry: nothing; the run is in block RUN_BLOCK, the course in course. Exit: 0
#   when it was kept, 1 when it is too long or there is no room.
.section .text.BestRunKeep, "ax", @progbits
.globl BestRunKeep
BestRunKeep:
    addiu $sp, $sp, -0x38
    lui $a0, %hi(run_tape)
    sw $ra, 0x14($sp)
    lh $a0, %lo(run_tape)($a0)
    jal MemoryAddress
     nop
    lw $v1, 0x4($v0)
    move $a3, $v0
    slti $at, $v1, 0xFD5
    bne $at, $zero, 1f
     nop
    b 104f
     li $v0, 0x1
1:
    lui $at, %hi(D_8010B203)
    sh $v1, %lo(flat_run)($at)
    lb $t6, 0xA($v0)
    lui $v1, %hi(flat_run)
    sb $t6, %lo(D_8010B202)($at)
    lb $t7, 0xB($v0)
    addiu $v1, $v1, %lo(flat_run)
    sb $t7, %lo(D_8010B203)($at)
    lw $t8, 0x4($v0)
    move $a2, $zero
    blez $t8, 3f
     move $a0, $v0
    li $a1, -0x41
2:
    lb $t9, 0xD($a0)
    addiu $a2, $a2, 0x1
    sb $t9, 0x4($v1)
    lb $t4, 0x11A1($a0)
    addiu $v1, $v1, 0x3
    sb $t4, 0x2($v1)
    lbu $t6, 0x2335($a0)
    addiu $a0, $a0, 0x1
    sb $t6, 0x3($v1)
    and $t7, $t6, $a1
    sb $t7, 0x3($v1)
    lw $t8, 0x4($v0)
    nop
    slt $at, $a2, $t8
    bne $at, $zero, 2b
     nop
3:
    lw $a1, 0x4($a3)
    lui $a0, %hi(flat_run)
    sll $t9, $a1, 2
    lui $a2, %hi(packed_run)
    subu $t9, $t9, $a1
    addiu $a1, $t9, 0x4
    addiu $a2, $a2, %lo(packed_run)
    jal BestRunPack
     addiu $a0, $a0, %lo(flat_run)
    bgez $v0, 4f
     move $t2, $v0
    b 104f
     li $v0, 0x1
4:
    lui $t3, %hi(course)
    lh $t3, %lo(course)($t3)
    move $v1, $zero
    beq $t3, $zero, 7f
     li $a3, 0x8
    lui $t1, %hi(save_records)
    addiu $t1, $t1, %lo(save_records)
    lhu $v1, 0x232($t1)
    nop
    beq $v1, $zero, 6f
     slti $at, $v1, 0x581
    bne $at, $zero, 5f
     nop
    b 7f
     nop
5:
    b 7f
     li $v1, 0x580
6:
    li $v1, 0x580
7:
    lui $t1, %hi(save_records)
    li $at, 0x1
    beq $t3, $at, 10f
     addiu $t1, $t1, %lo(save_records)
    lhu $a0, 0x236($t1)
    nop
    beq $a0, $zero, 9f
     slti $at, $a0, 0x581
    bne $at, $zero, 8f
     nop
    b 10f
     addu $v1, $v1, $a0
8:
    b 10f
     addiu $v1, $v1, 0x580
9:
    addiu $v1, $v1, 0x580
10:
    li $at, 0x2
    beq $t3, $at, 13f
     li $t0, 0x9
    lhu $a0, 0x23A($t1)
    nop
    beq $a0, $zero, 12f
     slti $at, $a0, 0x581
    bne $at, $zero, 11f
     nop
    b 13f
     addu $v1, $v1, $a0
11:
    b 13f
     addiu $v1, $v1, 0x580
12:
    addiu $v1, $v1, 0x580
13:
    li $at, 0x3
    beq $t3, $at, 17f
     li $at, 0x4
    lhu $a0, 0x23E($t1)
    nop
    beq $a0, $zero, 15f
     slti $at, $a0, 0x581
    bne $at, $zero, 14f
     nop
    b 16f
     addu $v1, $v1, $a0
14:
    b 16f
     addiu $v1, $v1, 0x580
15:
    addiu $v1, $v1, 0x580
16:
    li $at, 0x4
17:
    beq $t3, $at, 21f
     li $at, 0x5
    lhu $a0, 0x242($t1)
    nop
    beq $a0, $zero, 19f
     slti $at, $a0, 0x581
    bne $at, $zero, 18f
     nop
    b 20f
     addu $v1, $v1, $a0
18:
    b 20f
     addiu $v1, $v1, 0x580
19:
    addiu $v1, $v1, 0x580
20:
    li $at, 0x5
21:
    beq $t3, $at, 25f
     li $at, 0x6
    lhu $a0, 0x246($t1)
    nop
    beq $a0, $zero, 23f
     slti $at, $a0, 0x581
    bne $at, $zero, 22f
     nop
    b 24f
     addu $v1, $v1, $a0
22:
    b 24f
     addiu $v1, $v1, 0x580
23:
    addiu $v1, $v1, 0x580
24:
    li $at, 0x6
25:
    beq $t3, $at, 28f
     move $a2, $zero
    lhu $a0, 0x24A($t1)
    nop
    beq $a0, $zero, 27f
     slti $at, $a0, 0x581
    bne $at, $zero, 26f
     nop
    b 28f
     addu $v1, $v1, $a0
26:
    b 28f
     addiu $v1, $v1, 0x580
27:
    addiu $v1, $v1, 0x580
28:
    beq $a3, $t3, 31f
     nop
    lhu $a0, 0x24E($t1)
    nop
    beq $a0, $zero, 30f
     slti $at, $a0, 0x301
    bne $at, $zero, 29f
     nop
    b 31f
     addu $v1, $v1, $a0
29:
    b 31f
     addiu $v1, $v1, 0x300
30:
    addiu $v1, $v1, 0x300
31:
    beq $t0, $t3, 35f
     slti $at, $v0, 0x581
    lhu $a0, 0x252($t1)
    nop
    beq $a0, $zero, 33f
     slti $at, $a0, 0x301
    bne $at, $zero, 32f
     nop
    b 34f
     addu $v1, $v1, $a0
32:
    b 34f
     addiu $v1, $v1, 0x300
33:
    addiu $v1, $v1, 0x300
34:
    slti $at, $v0, 0x581
35:
    bne $at, $zero, 36f
     li $a0, 0x7500
    b 39f
     addu $v1, $v1, $v0
36:
    beq $t0, $t3, 37f
     nop
    bne $a3, $t3, 38f
     nop
37:
    b 39f
     addiu $v1, $v1, 0x300
38:
    addiu $v1, $v1, 0x580
39:
    slti $at, $v1, 0x3A81
    bne $at, $zero, 40f
     nop
    b 104f
     li $v0, 0x1
40:
    jal MemoryTake
     sw $t2, 0x1C($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x40($v1)
    lh $a0, 0x40($v1)
    jal MemoryAddress
     nop
    lui $t1, %hi(save_records)
    lui $v1, %hi(save_records)
    lui $a1, %hi(save_records+0x7500)
    lw $t2, 0x1C($sp)
    addiu $t1, $t1, %lo(save_records)
    addiu $a1, $a1, %lo(save_records+0x7500)
    addiu $v1, $v1, %lo(save_records)
    move $a0, $v0
41:
    lhu $t4, 0x256($v1)
    addiu $v1, $v1, 0x2
    sltu $at, $v1, $a1
    addiu $a0, $a0, 0x2
    bne $at, $zero, 41b
     sh $t4, -0x2($a0)
    lui $t3, %hi(course)
    lh $t3, %lo(course)($t3)
    move $a1, $zero
    beq $t3, $zero, 43f
     lui $at, %hi(save_records+0x234)
    lhu $v1, 0x232($t1)
    lui $at, %hi(save_records+0x234)
    beq $v1, $zero, 47f
     move $a2, $zero
    lhu $a3, 0x234($t1)
    blez $v1, 47f
     sh $zero, %lo(save_records+0x234)($at)
    sll $t5, $zero, 1
    sll $t6, $a3, 1
    addu $v1, $v0, $t6
    addu $a0, $t1, $t5
42:
    lhu $t7, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t7, 0x256($a0)
    lhu $t8, 0x232($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t8
    addiu $a1, $a1, 0x1
    bne $at, $zero, 42b
     addiu $a0, $a0, 0x2
    b 48f
     li $at, 0x1
43:
    sh $zero, %lo(save_records+0x234)($at)
    sh $t2, 0x232($t1)
    blez $t2, 47f
     move $a2, $zero
    andi $t0, $t2, 0x3
    beq $t0, $zero, 45f
     move $a3, $t0
    lui $t5, %hi(packed_run)
    addiu $t5, $t5, %lo(packed_run)
    sll $t9, $a1, 1
    sll $t4, $zero, 1
    addu $v1, $t4, $t5
    addu $a0, $t1, $t9
44:
    lhu $t6, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $a3, $a2, 44b
     sh $t6, 0x254($a0)
    beq $a2, $t2, 47f
45:
     lui $t9, %hi(packed_run)
    addiu $t9, $t9, %lo(packed_run)
    sll $t7, $a1, 1
    sll $t8, $a2, 1
    sll $t4, $t2, 1
    addu $a3, $t4, $t9
    addu $v1, $t8, $t9
    addu $a0, $t1, $t7
46:
    lhu $t6, 0x2($v1)
    lhu $t7, 0x4($v1)
    lhu $t8, 0x6($v1)
    lhu $t5, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a1, $a1, 0x4
    addiu $a0, $a0, 0x8
    sh $t6, 0x250($a0)
    sh $t7, 0x252($a0)
    sh $t8, 0x254($a0)
    bne $v1, $a3, 46b
     sh $t5, 0x24E($a0)
47:
    li $at, 0x1
48:
    beq $t3, $at, 50f
     move $a2, $zero
    lhu $a0, 0x236($t1)
    move $a2, $zero
    beq $a0, $zero, 55f
     li $at, 0x2
    lhu $a3, 0x238($t1)
    blez $a0, 54f
     sh $a1, 0x238($t1)
    sll $t4, $a1, 1
    sll $t9, $a3, 1
    addu $v1, $v0, $t9
    addu $a0, $t1, $t4
49:
    lhu $t5, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t5, 0x256($a0)
    lhu $t6, 0x236($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t6
    addiu $a1, $a1, 0x1
    bne $at, $zero, 49b
     addiu $a0, $a0, 0x2
    b 55f
     li $at, 0x2
50:
    sh $a1, 0x238($t1)
    blez $t2, 54f
     sh $t2, 0x236($t1)
    sll $t7, $a1, 1
    andi $t0, $t2, 0x3
    beq $t0, $zero, 52f
     addu $a0, $t1, $t7
    lui $t4, %hi(packed_run)
    addiu $t4, $t4, %lo(packed_run)
    sll $t8, $zero, 1
    addu $v1, $t8, $t4
    move $a3, $t0
51:
    lhu $t9, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $a3, $a2, 51b
     sh $t9, 0x254($a0)
    beq $a2, $t2, 54f
52:
     lui $t6, %hi(packed_run)
    addiu $t6, $t6, %lo(packed_run)
    sll $t5, $a2, 1
    sll $t7, $t2, 1
    addu $a3, $t7, $t6
    addu $v1, $t5, $t6
53:
    lhu $t4, 0x2($v1)
    lhu $t9, 0x4($v1)
    lhu $t5, 0x6($v1)
    lhu $t8, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a1, $a1, 0x4
    addiu $a0, $a0, 0x8
    sh $t4, 0x250($a0)
    sh $t9, 0x252($a0)
    sh $t5, 0x254($a0)
    bne $v1, $a3, 53b
     sh $t8, 0x24E($a0)
54:
    li $at, 0x2
55:
    beq $t3, $at, 57f
     move $a2, $zero
    lhu $a0, 0x23A($t1)
    move $a2, $zero
    beq $a0, $zero, 62f
     li $at, 0x3
    lhu $a3, 0x23C($t1)
    blez $a0, 61f
     sh $a1, 0x23C($t1)
    sll $t7, $a1, 1
    sll $t6, $a3, 1
    addu $v1, $v0, $t6
    addu $a0, $t1, $t7
56:
    lhu $t8, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t8, 0x256($a0)
    lhu $t4, 0x23A($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t4
    addiu $a1, $a1, 0x1
    bne $at, $zero, 56b
     addiu $a0, $a0, 0x2
    b 62f
     li $at, 0x3
57:
    sh $a1, 0x23C($t1)
    blez $t2, 61f
     sh $t2, 0x23A($t1)
    sll $t9, $a1, 1
    andi $t0, $t2, 0x3
    beq $t0, $zero, 59f
     addu $a0, $t1, $t9
    lui $t7, %hi(packed_run)
    addiu $t7, $t7, %lo(packed_run)
    sll $t5, $zero, 1
    addu $v1, $t5, $t7
    move $a3, $t0
58:
    lhu $t6, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $a3, $a2, 58b
     sh $t6, 0x254($a0)
    beq $a2, $t2, 61f
59:
     lui $t4, %hi(packed_run)
    addiu $t4, $t4, %lo(packed_run)
    sll $t8, $a2, 1
    sll $t9, $t2, 1
    addu $a3, $t9, $t4
    addu $v1, $t8, $t4
60:
    lhu $t7, 0x2($v1)
    lhu $t6, 0x4($v1)
    lhu $t8, 0x6($v1)
    lhu $t5, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a1, $a1, 0x4
    addiu $a0, $a0, 0x8
    sh $t7, 0x250($a0)
    sh $t6, 0x252($a0)
    sh $t8, 0x254($a0)
    bne $v1, $a3, 60b
     sh $t5, 0x24E($a0)
61:
    li $at, 0x3
62:
    beq $t3, $at, 64f
     move $a2, $zero
    lhu $a0, 0x23E($t1)
    move $a2, $zero
    beq $a0, $zero, 69f
     li $at, 0x4
    lhu $a3, 0x240($t1)
    blez $a0, 68f
     sh $a1, 0x240($t1)
    sll $t9, $a1, 1
    sll $t4, $a3, 1
    addu $v1, $v0, $t4
    addu $a0, $t1, $t9
63:
    lhu $t5, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t5, 0x256($a0)
    lhu $t7, 0x23E($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t7
    addiu $a1, $a1, 0x1
    bne $at, $zero, 63b
     addiu $a0, $a0, 0x2
    b 69f
     li $at, 0x4
64:
    sh $a1, 0x240($t1)
    blez $t2, 68f
     sh $t2, 0x23E($t1)
    sll $t6, $a1, 1
    andi $t0, $t2, 0x3
    beq $t0, $zero, 66f
     addu $a0, $t1, $t6
    lui $t9, %hi(packed_run)
    addiu $t9, $t9, %lo(packed_run)
    sll $t8, $zero, 1
    addu $v1, $t8, $t9
    move $a3, $t0
65:
    lhu $t4, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $a3, $a2, 65b
     sh $t4, 0x254($a0)
    beq $a2, $t2, 68f
66:
     lui $t7, %hi(packed_run)
    addiu $t7, $t7, %lo(packed_run)
    sll $t5, $a2, 1
    sll $t6, $t2, 1
    addu $a3, $t6, $t7
    addu $v1, $t5, $t7
67:
    lhu $t9, 0x2($v1)
    lhu $t4, 0x4($v1)
    lhu $t5, 0x6($v1)
    lhu $t8, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a1, $a1, 0x4
    addiu $a0, $a0, 0x8
    sh $t9, 0x250($a0)
    sh $t4, 0x252($a0)
    sh $t5, 0x254($a0)
    bne $v1, $a3, 67b
     sh $t8, 0x24E($a0)
68:
    li $at, 0x4
69:
    beq $t3, $at, 71f
     move $a2, $zero
    lhu $a0, 0x242($t1)
    move $a2, $zero
    beq $a0, $zero, 76f
     li $at, 0x5
    lhu $a3, 0x244($t1)
    blez $a0, 75f
     sh $a1, 0x244($t1)
    sll $t6, $a1, 1
    sll $t7, $a3, 1
    addu $v1, $v0, $t7
    addu $a0, $t1, $t6
70:
    lhu $t8, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t8, 0x256($a0)
    lhu $t9, 0x242($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t9
    addiu $a1, $a1, 0x1
    bne $at, $zero, 70b
     addiu $a0, $a0, 0x2
    b 76f
     li $at, 0x5
71:
    sh $a1, 0x244($t1)
    blez $t2, 75f
     sh $t2, 0x242($t1)
    sll $t4, $a1, 1
    andi $t0, $t2, 0x3
    beq $t0, $zero, 73f
     addu $a0, $t1, $t4
    lui $t6, %hi(packed_run)
    addiu $t6, $t6, %lo(packed_run)
    sll $t5, $zero, 1
    addu $v1, $t5, $t6
    move $a3, $t0
72:
    lhu $t7, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $a3, $a2, 72b
     sh $t7, 0x254($a0)
    beq $a2, $t2, 75f
73:
     lui $t9, %hi(packed_run)
    addiu $t9, $t9, %lo(packed_run)
    sll $t8, $a2, 1
    sll $t4, $t2, 1
    addu $a3, $t4, $t9
    addu $v1, $t8, $t9
74:
    lhu $t6, 0x2($v1)
    lhu $t7, 0x4($v1)
    lhu $t8, 0x6($v1)
    lhu $t5, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a1, $a1, 0x4
    addiu $a0, $a0, 0x8
    sh $t6, 0x250($a0)
    sh $t7, 0x252($a0)
    sh $t8, 0x254($a0)
    bne $v1, $a3, 74b
     sh $t5, 0x24E($a0)
75:
    li $at, 0x5
76:
    beq $t3, $at, 78f
     move $a2, $zero
    lhu $a0, 0x246($t1)
    move $a2, $zero
    beq $a0, $zero, 83f
     li $at, 0x6
    lhu $a3, 0x248($t1)
    blez $a0, 82f
     sh $a1, 0x248($t1)
    sll $t4, $a1, 1
    sll $t9, $a3, 1
    addu $v1, $v0, $t9
    addu $a0, $t1, $t4
77:
    lhu $t5, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t5, 0x256($a0)
    lhu $t6, 0x246($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t6
    addiu $a1, $a1, 0x1
    bne $at, $zero, 77b
     addiu $a0, $a0, 0x2
    b 83f
     li $at, 0x6
78:
    sh $a1, 0x248($t1)
    blez $t2, 82f
     sh $t2, 0x246($t1)
    sll $t7, $a1, 1
    andi $t0, $t2, 0x3
    beq $t0, $zero, 80f
     addu $a0, $t1, $t7
    lui $t4, %hi(packed_run)
    addiu $t4, $t4, %lo(packed_run)
    sll $t8, $zero, 1
    addu $v1, $t8, $t4
    move $a3, $t0
79:
    lhu $t9, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $a3, $a2, 79b
     sh $t9, 0x254($a0)
    beq $a2, $t2, 82f
80:
     lui $t6, %hi(packed_run)
    addiu $t6, $t6, %lo(packed_run)
    sll $t5, $a2, 1
    sll $t7, $t2, 1
    addu $a3, $t7, $t6
    addu $v1, $t5, $t6
81:
    lhu $t4, 0x2($v1)
    lhu $t9, 0x4($v1)
    lhu $t5, 0x6($v1)
    lhu $t8, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a1, $a1, 0x4
    addiu $a0, $a0, 0x8
    sh $t4, 0x250($a0)
    sh $t9, 0x252($a0)
    sh $t5, 0x254($a0)
    bne $v1, $a3, 81b
     sh $t8, 0x24E($a0)
82:
    li $at, 0x6
83:
    beq $t3, $at, 85f
     move $a2, $zero
    lhu $a0, 0x24A($t1)
    move $a2, $zero
    beq $a0, $zero, 90f
     li $at, 0x8
    lhu $a3, 0x24C($t1)
    blez $a0, 89f
     sh $a1, 0x24C($t1)
    sll $t7, $a1, 1
    sll $t6, $a3, 1
    addu $v1, $v0, $t6
    addu $a0, $t1, $t7
84:
    lhu $t8, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t8, 0x256($a0)
    lhu $t4, 0x24A($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t4
    addiu $a1, $a1, 0x1
    bne $at, $zero, 84b
     addiu $a0, $a0, 0x2
    b 90f
     li $at, 0x8
85:
    sh $a1, 0x24C($t1)
    blez $t2, 89f
     sh $t2, 0x24A($t1)
    sll $t9, $a1, 1
    andi $t0, $t2, 0x3
    beq $t0, $zero, 87f
     addu $a0, $t1, $t9
    lui $t7, %hi(packed_run)
    addiu $t7, $t7, %lo(packed_run)
    sll $t5, $zero, 1
    addu $v1, $t5, $t7
    move $a3, $t0
86:
    lhu $t6, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $a3, $a2, 86b
     sh $t6, 0x254($a0)
    beq $a2, $t2, 89f
87:
     lui $t4, %hi(packed_run)
    addiu $t4, $t4, %lo(packed_run)
    sll $t8, $a2, 1
    sll $t9, $t2, 1
    addu $a3, $t9, $t4
    addu $v1, $t8, $t4
88:
    lhu $t7, 0x2($v1)
    lhu $t6, 0x4($v1)
    lhu $t8, 0x6($v1)
    lhu $t5, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a1, $a1, 0x4
    addiu $a0, $a0, 0x8
    sh $t7, 0x250($a0)
    sh $t6, 0x252($a0)
    sh $t8, 0x254($a0)
    bne $v1, $a3, 88b
     sh $t5, 0x24E($a0)
89:
    li $at, 0x8
90:
    beq $t3, $at, 92f
     move $a2, $zero
    lhu $a0, 0x24E($t1)
    move $a2, $zero
    beq $a0, $zero, 97f
     li $at, 0x9
    lhu $a3, 0x250($t1)
    blez $a0, 96f
     sh $a1, 0x250($t1)
    sll $t9, $a1, 1
    sll $t4, $a3, 1
    addu $v1, $v0, $t4
    addu $a0, $t1, $t9
91:
    lhu $t5, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t5, 0x256($a0)
    lhu $t7, 0x24E($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t7
    addiu $a1, $a1, 0x1
    bne $at, $zero, 91b
     addiu $a0, $a0, 0x2
    b 97f
     li $at, 0x9
92:
    sh $a1, 0x250($t1)
    blez $t2, 96f
     sh $t2, 0x24E($t1)
    sll $t6, $a1, 1
    andi $t0, $t2, 0x3
    beq $t0, $zero, 94f
     addu $a0, $t1, $t6
    lui $t9, %hi(packed_run)
    addiu $t9, $t9, %lo(packed_run)
    sll $t8, $zero, 1
    addu $v1, $t8, $t9
    move $a3, $t0
93:
    lhu $t4, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a1, $a1, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $a3, $a2, 93b
     sh $t4, 0x254($a0)
    beq $a2, $t2, 96f
94:
     lui $t7, %hi(packed_run)
    addiu $t7, $t7, %lo(packed_run)
    sll $t5, $a2, 1
    sll $t6, $t2, 1
    addu $a3, $t6, $t7
    addu $v1, $t5, $t7
95:
    lhu $t9, 0x2($v1)
    lhu $t4, 0x4($v1)
    lhu $t5, 0x6($v1)
    lhu $t8, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a1, $a1, 0x4
    addiu $a0, $a0, 0x8
    sh $t9, 0x250($a0)
    sh $t4, 0x252($a0)
    sh $t5, 0x254($a0)
    bne $v1, $a3, 95b
     sh $t8, 0x24E($a0)
96:
    li $at, 0x9
97:
    beq $t3, $at, 99f
     move $a2, $zero
    lhu $a0, 0x252($t1)
    move $a2, $zero
    beq $a0, $zero, 103f
     nop
    lhu $a3, 0x254($t1)
    blez $a0, 103f
     sh $a1, 0x254($t1)
    sll $t6, $a1, 1
    sll $t7, $a3, 1
    addu $v1, $v0, $t7
    addu $a0, $t1, $t6
98:
    lhu $t8, 0x0($v1)
    addiu $a2, $a2, 0x1
    sh $t8, 0x256($a0)
    lhu $t9, 0x252($t1)
    addiu $v1, $v1, 0x2
    slt $at, $a2, $t9
    bne $at, $zero, 98b
     addiu $a0, $a0, 0x2
    b 103f
     nop
99:
    sh $a1, 0x254($t1)
    blez $t2, 103f
     sh $t2, 0x252($t1)
    lui $t5, %hi(save_records)
    addiu $t5, $t5, %lo(save_records)
    sll $t4, $a1, 1
    andi $t0, $t2, 0x3
    beq $t0, $zero, 101f
     addu $a0, $t4, $t5
    lui $t7, %hi(packed_run)
    addiu $t7, $t7, %lo(packed_run)
    sll $t6, $zero, 1
    addu $v1, $t6, $t7
    move $v0, $t0
100:
    lhu $t8, 0x0($v1)
    addiu $a2, $a2, 0x1
    addiu $a0, $a0, 0x2
    addiu $v1, $v1, 0x2
    bne $v0, $a2, 100b
     sh $t8, 0x254($a0)
    beq $a2, $t2, 103f
101:
     lui $t4, %hi(packed_run)
    addiu $t4, $t4, %lo(packed_run)
    sll $t9, $a2, 1
    sll $t5, $t2, 1
    addu $v0, $t5, $t4
    addu $v1, $t9, $t4
102:
    lhu $t7, 0x2($v1)
    lhu $t8, 0x4($v1)
    lhu $t9, 0x6($v1)
    lhu $t6, 0x0($v1)
    addiu $v1, $v1, 0x8
    addiu $a0, $a0, 0x8
    sh $t7, 0x250($a0)
    sh $t8, 0x252($a0)
    sh $t9, 0x254($a0)
    bne $v1, $v0, 102b
     sh $t6, 0x24E($a0)
103:
    lui $a0, %hi(loaded_blocks+0x40)
    lh $a0, %lo(loaded_blocks+0x40)($a0)
    jal MemoryGive
     nop
    move $v0, $zero
104:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x38
    jr $ra
     nop

# @routine 80041A20 BestRunUnpack
# WHAT IT DOES: Unpacks the course's kept run for the rider that repeats it.
# HOW: Finds the packed run by the course; a course without one of its own takes the
#   first word of data. Undoes BestRunPack into flat_run, then spreads the frames into
#   the arrays of the run in block KEPT_RUN_BLOCK.
# Entry: nothing; the course is in course. Exit: that block holds the run.
# @table 800E1170 BestRunUnpack_table
.section .text.BestRunUnpack, "ax", @progbits
.globl BestRunUnpack
BestRunUnpack:
    addiu $sp, $sp, -0x20
    sw $s1, 0x18($sp)
    lui $s1, %hi(course)
    addiu $s1, $s1, %lo(course)
    lhu $t6, 0x0($s1)
    lui $v0, %hi(save_records+0x256)
    addiu $v0, $v0, %lo(save_records+0x256)
    sltiu $at, $t6, 0xA
    sw $ra, 0x1C($sp)
    sw $s0, 0x14($sp)
    move $v1, $zero
    beq $at, $zero, 10f
     move $t1, $v0
    sll $t6, $t6, 2
    lui $at, %hi(BestRunUnpack_table)
    addu $at, $at, $t6
    lw $t6, %lo(BestRunUnpack_table)($at)
    nop
    jr $t6
     nop
1:
    lui $t7, %hi(save_records+0x234)
    lhu $t7, %lo(save_records+0x234)($t7)
    nop
    sll $t8, $t7, 1
    b 10f
     addu $t1, $v0, $t8
2:
    lui $t9, %hi(save_records+0x238)
    lhu $t9, %lo(save_records+0x238)($t9)
    nop
    sll $t3, $t9, 1
    b 10f
     addu $t1, $v0, $t3
3:
    lui $t4, %hi(save_records+0x23C)
    lhu $t4, %lo(save_records+0x23C)($t4)
    nop
    sll $t5, $t4, 1
    b 10f
     addu $t1, $v0, $t5
4:
    lui $t6, %hi(save_records+0x240)
    lhu $t6, %lo(save_records+0x240)($t6)
    nop
    sll $t7, $t6, 1
    b 10f
     addu $t1, $v0, $t7
5:
    lui $t8, %hi(save_records+0x244)
    lhu $t8, %lo(save_records+0x244)($t8)
    nop
    sll $t9, $t8, 1
    b 10f
     addu $t1, $v0, $t9
6:
    lui $t3, %hi(save_records+0x248)
    lhu $t3, %lo(save_records+0x248)($t3)
    nop
    sll $t4, $t3, 1
    b 10f
     addu $t1, $v0, $t4
7:
    lui $t5, %hi(save_records+0x24C)
    lhu $t5, %lo(save_records+0x24C)($t5)
    nop
    sll $t6, $t5, 1
    b 10f
     addu $t1, $v0, $t6
8:
    lui $t7, %hi(save_records+0x250)
    lhu $t7, %lo(save_records+0x250)($t7)
    nop
    sll $t8, $t7, 1
    b 10f
     addu $t1, $v0, $t8
9:
    lui $t9, %hi(save_records+0x254)
    lhu $t9, %lo(save_records+0x254)($t9)
    nop
    sll $t3, $t9, 1
    addu $t1, $v0, $t3
10:
    lui $s0, %hi(flat_run)
    lhu $t2, 0x0($t1)
    addiu $t1, $t1, 0x2
    addiu $s0, $s0, %lo(flat_run)
11:
    slt $at, $v1, $t2
    beq $at, $zero, 17f
     move $a0, $zero
    lhu $v0, 0x0($t1)
    addu $t6, $s0, $v1
    sra $a2, $v0, 10
    andi $t4, $a2, 0x3F
    bne $t4, $zero, 12f
     move $a2, $t4
    sb $v0, 0x0($t6)
    addiu $v1, $v1, 0x1
    b 11b
     addiu $t1, $t1, 0x2
12:
    andi $a3, $v0, 0x3FF
    blez $a2, 16f
     subu $a3, $v1, $a3
    andi $t0, $a2, 0x3
    beq $t0, $zero, 14f
     move $a1, $t0
    addu $v0, $a3, $s0
13:
    lbu $t8, 0x0($v0)
    addu $t9, $s0, $v1
    addiu $a0, $a0, 0x1
    addiu $v1, $v1, 0x1
    addiu $v0, $v0, 0x1
    bne $a1, $a0, 13b
     sb $t8, 0x0($t9)
    beq $a0, $a2, 16f
14:
     addu $t3, $a3, $a0
    addu $v0, $t3, $s0
15:
    lbu $t4, 0x0($v0)
    addu $t5, $s0, $v1
    sb $t4, 0x0($t5)
    lbu $t6, 0x1($v0)
    addiu $v1, $v1, 0x1
    addu $t7, $s0, $v1
    sb $t6, 0x0($t7)
    lbu $t8, 0x2($v0)
    addiu $v1, $v1, 0x1
    addu $t9, $s0, $v1
    sb $t8, 0x0($t9)
    lbu $t3, 0x3($v0)
    addiu $v1, $v1, 0x1
    addu $t4, $s0, $v1
    addiu $a0, $a0, 0x4
    addiu $v1, $v1, 0x1
    addiu $v0, $v0, 0x4
    bne $a0, $a2, 15b
     sb $t3, 0x0($t4)
16:
    b 11b
     addiu $t1, $t1, 0x2
17:
    lui $a0, %hi(pak_run_tape)
    lh $a0, %lo(pak_run_tape)($a0)
    jal MemoryAddress
     nop
    sw $zero, 0x0($v0)
    lh $t5, 0x0($s0)
    li $t6, 0x1
    sb $t6, 0x8($v0)
    sw $t5, 0x4($v0)
    lh $t7, 0x0($s1)
    move $a2, $zero
    sb $t7, 0x9($v0)
    lb $t8, 0x2($s0)
    lui $v1, %hi(flat_run)
    sb $t8, 0xA($v0)
    lb $t9, 0x3($s0)
    sb $zero, 0xC($v0)
    blez $t5, 19f
     sb $t9, 0xB($v0)
    addiu $v1, $v1, %lo(flat_run)
    move $a0, $v0
18:
    lb $t4, 0x4($v1)
    addiu $a2, $a2, 0x1
    sb $t4, 0xD($a0)
    lb $t5, 0x5($v1)
    addiu $v1, $v1, 0x3
    sb $t5, 0x11A1($a0)
    lbu $t6, 0x3($v1)
    addiu $a0, $a0, 0x1
    sb $t6, 0x2334($a0)
    lw $t7, 0x4($v0)
    nop
    slt $at, $a2, $t7
    bne $at, $zero, 18b
     nop
19:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.BestRunUnpack_table, "a", @progbits
BestRunUnpack_table:
    .word 1b
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 10b
    .word 8b
    .word 9b
