# Who rides where: how far each rider is down the course, the order they are in,
# and the end of the race for each.

.set noreorder
.set noat
.set nomacro

# @routine 80087600 RaceAlongGet
# WHAT IT DOES: Says how far down the course a rider is, so that riders on a
#   side way can be told apart from those on the main one.
# HOW: Eight steps to a segment. Side ways have segments of their own at the end
#   of the list; course by course they are laid beside the stretch of the main
#   way they pass, scaled to its length. A piece that lies across the start is
#   counted backwards, and then the second number changes sign.
# Entry: rider; at, where to put the distance; side, the finer number beside it.
#   Exit: nothing.
# @table 800E18C0 RaceAlongGet_table
.section .text.RaceAlongGet, "ax", @progbits
.globl RaceAlongGet
RaceAlongGet:
    sll $t6, $a0, 2
    subu $t6, $t6, $a0
    sll $t6, $t6, 5
    addu $t6, $t6, $a0
    sll $t6, $t6, 2
    subu $t6, $t6, $a0
    lui $t7, %hi(riders)
    addiu $t7, $t7, %lo(riders)
    sll $t6, $t6, 2
    addu $v0, $t6, $t7
    lh $t8, 0x502($v0)
    lui $t1, %hi(course)
    sll $t9, $t8, 3
    sw $t9, 0x0($a1)
    lw $t0, 0x504($v0)
    nop
    sw $t0, 0x0($a2)
    lhu $t1, %lo(course)($t1)
    nop
    sltiu $at, $t1, 0x9
    beq $at, $zero, 25f
     sll $t1, $t1, 2
    lui $at, %hi(RaceAlongGet_table)
    addu $at, $at, $t1
    lw $t1, %lo(RaceAlongGet_table)($at)
    nop
    jr $t1
     nop
1:
    lw $v0, 0x0($a1)
    nop
    slti $at, $v0, 0x580
    bne $at, $zero, 25f
     li $t2, 0x598
    subu $t3, $t2, $v0
    sw $t3, 0x0($a1)
    lw $t4, 0x0($a2)
    nop
    subu $t5, $zero, $t4
    jr $ra
     sw $t5, 0x0($a2)
2:
    lw $v0, 0x0($a1)
    li $t6, 0x4A8
    slti $at, $v0, 0x4A8
    bne $at, $zero, 25f
     subu $t7, $t6, $v0
    sw $t7, 0x0($a1)
    lw $t8, 0x0($a2)
    nop
    subu $t9, $zero, $t8
    jr $ra
     sw $t9, 0x0($a2)
3:
    lw $v0, 0x0($a1)
    nop
    slti $at, $v0, 0x490
    bne $at, $zero, 4f
     slti $at, $v0, 0x4B9
    beq $at, $zero, 5f
     slti $at, $v0, 0x4C0
    li $t0, 0x490
    subu $t1, $t0, $v0
    sw $t1, 0x0($a1)
    lw $t2, 0x0($a2)
    nop
    subu $t3, $zero, $t2
    jr $ra
     sw $t3, 0x0($a2)
4:
    slti $at, $v0, 0x4C0
5:
    bne $at, $zero, 7f
     slti $at, $v0, 0x4D1
    beq $at, $zero, 8f
     slti $at, $v0, 0x4D8
    sll $t4, $v0, 3
    subu $t4, $t4, $v0
    lui $at, 0xFFFE                      # 0xFFFEF600
    ori $at, $at, 0xF600
    sll $t4, $t4, 3
    addu $t5, $t4, $at
    bgez $t5, 6f
     sra $t6, $t5, 4
    addiu $at, $t5, 0xF
    sra $t6, $at, 4
6:
    addiu $t7, $t6, 0x80
    jr $ra
     sw $t7, 0x0($a1)
7:
    slti $at, $v0, 0x4D8
8:
    bne $at, $zero, 9f
     slti $at, $v0, 0x5C1
    beq $at, $zero, 10f
     slti $at, $v0, 0x5C8
    sll $t8, $v0, 3
    addu $t8, $t8, $v0
    lui $at, 0xFFFA                      # 0xFFFA8D00
    ori $at, $at, 0x8D00
    sll $t8, $t8, 5
    addu $t9, $t8, $at
    li $at, 0xE8
    div $zero, $t9, $at
    mflo $t0
    addiu $t1, $t0, 0x188
    jr $ra
     sw $t1, 0x0($a1)
9:
    slti $at, $v0, 0x5C8
10:
    bne $at, $zero, 25f
     slti $at, $v0, 0x621
    beq $at, $zero, 25f
     li $v1, 0x58
    multu $v0, $v1
    lui $at, 0xFFFE                      # 0xFFFE0340
    ori $at, $at, 0x340
    mflo $t2
    addu $t3, $t2, $at
    nop
    div $zero, $t3, $v1
    bne $v1, $zero, 11f
     nop
    break 7
11:
    li $at, -0x1
    bne $v1, $at, 12f
     lui $at, 0x8000                      # 0x80000000
    bne $t3, $at, 12f
     nop
    break 6
12:
    mflo $t4
    addiu $t5, $t4, 0x290
    jr $ra
     sw $t5, 0x0($a1)
13:
    lw $v0, 0x0($a1)
    nop
    slti $at, $v0, 0x628
    bne $at, $zero, 14f
     slti $at, $v0, 0x649
    beq $at, $zero, 14f
     li $t6, 0x628
    subu $t7, $t6, $v0
    sw $t7, 0x0($a1)
    lw $t8, 0x0($a2)
    nop
    subu $t9, $zero, $t8
    jr $ra
     sw $t9, 0x0($a2)
14:
    slti $at, $v0, 0x650
    bne $at, $zero, 15f
     slti $at, $v0, 0x7D1
    beq $at, $zero, 15f
     sll $t0, $v0, 2
    addu $t0, $t0, $v0
    sll $t0, $t0, 3
    subu $t0, $t0, $v0
    lui $at, 0xFFF8                      # 0xFFF84E80
    ori $at, $at, 0x4E80
    sll $t0, $t0, 3
    addu $t1, $t0, $at
    li $at, 0x180
    div $zero, $t1, $at
    mflo $t2
    addiu $t3, $t2, 0x60
    jr $ra
     sw $t3, 0x0($a1)
15:
    slti $at, $v0, 0x7D8
    bne $at, $zero, 16f
     slti $at, $v0, 0x8E1
    beq $at, $zero, 16f
     sll $t4, $v0, 2
    subu $t4, $t4, $v0
    sll $t4, $t4, 3
    subu $t4, $t4, $v0
    lui $at, 0xFFFA                      # 0xFFFA5CC0
    ori $at, $at, 0x5CC0
    sll $t4, $t4, 3
    addu $t5, $t4, $at
    li $at, 0x108
    div $zero, $t5, $at
    mflo $t6
    addiu $t7, $t6, 0x2F0
    jr $ra
     sw $t7, 0x0($a1)
16:
    slti $at, $v0, 0x8E8
    bne $at, $zero, 25f
     slti $at, $v0, 0x921
    beq $at, $zero, 25f
     sll $t8, $v0, 2
    subu $t8, $t8, $v0
    sll $t8, $t8, 2
    addu $t8, $t8, $v0
    lui $at, 0xFFFC                      # 0xFFFC61C0
    ori $at, $at, 0x61C0
    sll $t8, $t8, 3
    addu $t9, $t8, $at
    li $at, 0x38
    div $zero, $t9, $at
    mflo $t0
    addiu $t1, $t0, 0x520
    jr $ra
     sw $t1, 0x0($a1)
17:
    lw $v0, 0x0($a1)
    nop
    slti $at, $v0, 0x618
    bne $at, $zero, 18f
     slti $at, $v0, 0x641
    beq $at, $zero, 18f
     li $t2, 0x618
    subu $t3, $t2, $v0
    sw $t3, 0x0($a1)
    lw $t4, 0x0($a2)
    nop
    subu $t5, $zero, $t4
    sw $t5, 0x0($a2)
    lw $v0, 0x0($a1)
    nop
18:
    slti $at, $v0, 0x648
    bne $at, $zero, 25f
     slti $at, $v0, 0x699
    beq $at, $zero, 25f
     sll $t6, $v0, 3
    subu $t6, $t6, $v0
    lui $at, 0xFFFD                      # 0xFFFD4080
    ori $at, $at, 0x4080
    sll $t6, $t6, 4
    addu $t7, $t6, $at
    li $at, 0x50
    div $zero, $t7, $at
    mflo $t8
    addiu $t9, $t8, 0x380
    jr $ra
     sw $t9, 0x0($a1)
19:
    lw $v0, 0x0($a1)
    nop
    slti $at, $v0, 0x6D0
    bne $at, $zero, 20f
     slti $at, $v0, 0x6F9
    beq $at, $zero, 20f
     li $t0, 0x6F8
    subu $t1, $t0, $v0
    sw $t1, 0x0($a1)
    lw $t2, 0x0($a2)
    nop
    subu $t3, $zero, $t2
    sw $t3, 0x0($a2)
    lw $v0, 0x0($a1)
    nop
20:
    slti $at, $v0, 0x700
    bne $at, $zero, 21f
     slti $at, $v0, 0x7E9
    beq $at, $zero, 21f
     sll $t4, $v0, 2
    subu $t4, $t4, $v0
    sll $t4, $t4, 2
    addu $t4, $t4, $v0
    lui $at, 0xFFFA                      # 0xFFFA5000
    ori $at, $at, 0x5000
    sll $t4, $t4, 4
    addu $t5, $t4, $at
    li $at, 0xE8
    div $zero, $t5, $at
    mflo $t6
    addiu $t7, $t6, 0x1A0
    jr $ra
     sw $t7, 0x0($a1)
21:
    slti $at, $v0, 0x7F0
    bne $at, $zero, 22f
     slti $at, $v0, 0xA01
    beq $at, $zero, 22f
     sll $t8, $v0, 2
    addu $t8, $t8, $v0
    lui $at, 0xFFEC                      # 0xFFEC2800
    ori $at, $at, 0x2800
    sll $t8, $t8, 7
    addu $t9, $t8, $at
    li $at, 0x210
    div $zero, $t9, $at
    mflo $t0
    addiu $t1, $t0, 0x2C8
    jr $ra
     sw $t1, 0x0($a1)
22:
    slti $at, $v0, 0xA08
    bne $at, $zero, 25f
     slti $at, $v0, 0xA39
    beq $at, $zero, 25f
     sll $t2, $v0, 3
    addu $t2, $t2, $v0
    lui $at, 0xFFFD                      # 0xFFFD2DC0
    ori $at, $at, 0x2DC0
    sll $t2, $t2, 3
    addu $t3, $t2, $at
    li $at, 0x30
    div $zero, $t3, $at
    mflo $t4
    addiu $t5, $t4, 0x550
    jr $ra
     sw $t5, 0x0($a1)
23:
    lw $v0, 0x0($a1)
    nop
    slti $at, $v0, 0x7B8
    bne $at, $zero, 25f
     slti $at, $v0, 0x7E1
    beq $at, $zero, 25f
     li $t6, 0x7F8
    subu $t7, $t6, $v0
    sw $t7, 0x0($a1)
    lw $t8, 0x0($a2)
    nop
    subu $t9, $zero, $t8
    jr $ra
     sw $t9, 0x0($a2)
24:
    lw $v0, 0x0($a1)
    nop
    slti $at, $v0, 0x1F0
    bne $at, $zero, 25f
     slti $at, $v0, 0x219
    beq $at, $zero, 25f
     li $t0, 0x1F0
    subu $t1, $t0, $v0
    sw $t1, 0x0($a1)
    lw $t2, 0x0($a2)
    nop
    subu $t3, $zero, $t2
    sw $t3, 0x0($a2)
25:
    jr $ra
     nop
.section .rodata.RaceAlongGet_table, "a", @progbits
RaceAlongGet_table:
    .word 1b
    .word 2b
    .word 3b
    .word 13b
    .word 17b
    .word 19b
    .word 23b
    .word 25b
    .word 24b

# @routine 80087AFC RaceOrderSort
# WHAT IT DOES: Puts the riders in order, first to last.
# HOW: Sorts them by last frame's order, then by laps, distance and the finer
#   number, so that equals keep their places; one who has finished keeps his.
#   Before the start they stand in the order they were made.
# Entry: nothing. Exit: nothing; race_order lists the riders and place is each
#   one's place, 0 for the first.
.section .text.RaceOrderSort, "ax", @progbits
.globl RaceOrderSort
RaceOrderSort:
    addiu $sp, $sp, -0x90
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    li $at, 0x2
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    beq $t6, $at, 18f
     sw $s0, 0x18($sp)
    lui $t7, %hi(scene_signal)
    lw $t7, %lo(scene_signal)($t7)
    lui $v0, %hi(race_order)
    andi $t8, $t7, 0x1
    beq $t8, $zero, 1f
     addiu $v0, $v0, %lo(race_order)
    li $t9, 0x1
    li $t6, 0x2
    li $t7, 0x3
    sb $zero, 0x0($v0)
    sb $t9, 0x1($v0)
    sb $t6, 0x2($v0)
    b 18f
     sb $t7, 0x3($v0)
1:
    lui $s2, %hi(rider_count)
    lb $s2, %lo(rider_count)($s2)
    li $t8, 0x1
    li $t9, 0x2
    li $t6, 0x3
    sb $zero, 0x8C($sp)
    sb $t8, 0x8D($sp)
    sb $t9, 0x8E($sp)
    sb $t6, 0x8F($sp)
    blez $s2, 4f
     move $s1, $zero
    lui $v0, %hi(riders)
    addiu $v0, $v0, %lo(riders)
    addiu $s0, $sp, 0x7C
    addiu $s3, $sp, 0x6C
2:
    move $a0, $s1
    move $a1, $s0
    move $a2, $s3
    jal RaceAlongGet
     sw $v0, 0x50($sp)
    lw $v0, 0x50($sp)
    addiu $s1, $s1, 0x1
    lw $t7, 0x2FC($v0)
    addiu $s3, $s3, 0x4
    sll $t8, $t7, 5
    bgez $t8, 3f
     lui $s2, %hi(rider_count)
    lw $t9, 0x0($s0)
    lh $t6, 0x57C($v0)
    nop
    addu $t7, $t9, $t6
    sw $t7, 0x0($s0)
3:
    lb $s2, %lo(rider_count)($s2)
    addiu $s0, $s0, 0x4
    slt $at, $s1, $s2
    bne $at, $zero, 2b
     addiu $v0, $v0, 0x60C
    move $s1, $zero
4:
    addiu $s4, $s2, -0x1
    blez $s4, 9f
     lui $t3, %hi(riders)
    addiu $t3, $t3, %lo(riders)
    li $t4, 0x60C
5:
    addiu $s3, $s1, 0x1
    slt $at, $s3, $s2
    beq $at, $zero, 8f
     move $t2, $s3
    addiu $t8, $sp, 0x8C
    addu $v1, $t2, $t8
    addu $t1, $s1, $t8
    addu $a2, $s2, $t8
6:
    lb $a0, 0x0($v1)
    lb $a1, 0x0($t1)
    multu $a0, $t4
    mflo $t9
    addu $t6, $t3, $t9
    lb $t7, 0x509($t6)
    multu $a1, $t4
    mflo $t8
    addu $t9, $t3, $t8
    lb $t6, 0x509($t9)
    nop
    slt $at, $t7, $t6
    beq $at, $zero, 7f
     nop
    sb $a0, 0x0($t1)
    sb $a1, 0x0($v1)
7:
    addiu $v1, $v1, 0x1
    sltu $at, $v1, $a2
    bne $at, $zero, 6b
     nop
8:
    slt $at, $s3, $s4
    bne $at, $zero, 5b
     move $s1, $s3
    move $s1, $zero
9:
    lui $t3, %hi(riders)
    addiu $t3, $t3, %lo(riders)
    blez $s4, 16f
     li $t4, 0x60C
    addiu $s0, $sp, 0x8C
    addiu $ra, $sp, 0x6C
    addiu $t5, $sp, 0x7C
10:
    addiu $s3, $s1, 0x1
    slt $at, $s3, $s2
    beq $at, $zero, 15f
     move $t2, $s3
    addu $t1, $s0, $s1
11:
    lb $a1, 0x0($t1)
    addu $v1, $s0, $t2
    multu $a1, $t4
    mflo $t8
    addu $v0, $t3, $t8
    lw $t9, 0x2FC($v0)
    nop
    andi $t7, $t9, 0x40
    bne $t7, $zero, 14f
     nop
    lb $a0, 0x0($v1)
    nop
    multu $a0, $t4
    mflo $t6
    addu $a2, $t3, $t6
    lw $t8, 0x2FC($a2)
    nop
    andi $t9, $t8, 0x40
    bne $t9, $zero, 14f
     nop
    lb $a3, 0x508($v0)
    lb $t0, 0x508($a2)
    nop
    slt $at, $a3, $t0
    beq $at, $zero, 12f
     nop
    sb $a0, 0x0($t1)
    b 14f
     sb $a1, 0x0($v1)
12:
    bne $a3, $t0, 14f
     sll $v0, $a1, 2
    sll $a3, $a0, 2
    addu $t6, $t5, $a3
    addu $t7, $t5, $v0
    lw $a2, 0x0($t7)
    lw $t0, 0x0($t6)
    nop
    slt $at, $a2, $t0
    beq $at, $zero, 13f
     nop
    sb $a0, 0x0($t1)
    b 14f
     sb $a1, 0x0($v1)
13:
    bne $a2, $t0, 14f
     addu $t8, $ra, $v0
    addu $t7, $ra, $a3
    lw $t6, 0x0($t7)
    lw $t9, 0x0($t8)
    nop
    slt $at, $t9, $t6
    beq $at, $zero, 14f
     nop
    sb $a0, 0x0($t1)
    sb $a1, 0x0($v1)
14:
    addiu $t2, $t2, 0x1
    slt $at, $t2, $s2
    bne $at, $zero, 11b
     nop
15:
    slt $at, $s3, $s4
    bne $at, $zero, 10b
     move $s1, $s3
    move $s1, $zero
16:
    blez $s2, 18f
     lui $v1, %hi(race_order)
    addiu $v1, $v1, %lo(race_order)
    addiu $t1, $sp, 0x8C
17:
    lb $t8, 0x0($t1)
    addiu $t1, $t1, 0x1
    multu $t8, $t4
    addiu $v1, $v1, 0x1
    mflo $t7
    addu $v0, $t3, $t7
    sb $s1, 0x509($v0)
    lhu $t9, 0x0($v0)
    addiu $s1, $s1, 0x1
    slt $at, $s1, $s2
    bne $at, $zero, 17b
     sb $t9, -0x1($v1)
18:
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x90

# @routine 80087E14 RaceFinishCheck
# WHAT IT DOES: Ends the race for a rider who crosses the line on his last lap.
# HOW: On the last lap, in the course's end segment and not down (flag 0x1000),
#   he gets the flag FINISHED; outside a replay some players get an object too.
# Entry: the rider. Exit: nothing.
.section .text.RaceFinishCheck, "ax", @progbits
.globl RaceFinishCheck
RaceFinishCheck:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lw $v0, 0x2FC($a0)
    move $a3, $a0
    andi $t6, $v0, 0x40
    bne $t6, $zero, 1f
     lui $t8, %hi(lap_count)
    lh $t8, %lo(lap_count)($t8)
    lb $t7, 0x508($a0)
    addiu $t9, $t8, -0x1
    slt $at, $t7, $t9
    bne $at, $zero, 1f
     lui $t1, %hi(course)
    lh $t1, %lo(course)($t1)
    lui $t3, %hi(course_info)
    sll $t2, $t1, 3
    addu $t2, $t2, $t1
    sll $t2, $t2, 3
    addu $t3, $t3, $t2
    lh $t3, %lo(course_info)($t3)
    lh $t0, 0x502($a0)
    andi $t4, $v0, 0x1000
    bne $t0, $t3, 2f
     lw $ra, 0x14($sp)
    bne $t4, $zero, 1f
     ori $t5, $v0, 0x40
    sw $t5, 0x2FC($a0)
    lui $t6, %hi(replay_on)
    lbu $t6, %lo(replay_on)($t6)
    nop
    bne $t6, $zero, 2f
     lw $ra, 0x14($sp)
    lhu $t8, 0x0($a0)
    lui $t9, %hi(camera_shown)
    sll $t7, $t8, 2
    subu $t7, $t7, $t8
    sll $t7, $t7, 2
    subu $t7, $t7, $t8
    sll $t7, $t7, 4
    addu $t9, $t9, $t7
    lb $t9, %lo(camera_shown)($t9)
    lui $a0, %hi(ViewSignInit)
    beq $t9, $zero, 1f
     addiu $a0, $a0, %lo(ViewSignInit)
    li $a1, 0x6
    li $a2, 0x64
    jal ObjectMake
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    beq $v0, $zero, 2f
     lw $ra, 0x14($sp)
    lhu $t1, 0x0($a3)
    nop
    sh $t1, 0x10($v0)
1:
    lw $ra, 0x14($sp)
2:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
