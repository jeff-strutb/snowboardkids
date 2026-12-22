# What the computer riders go by: whom to ride against, the marks on the course
# where something is to be done, and how far to keep to the side.

.set noreorder
.set noat
.set nomacro

# @routine 8007B250 ComputerPlanChoose
# WHAT IT DOES: Tells each computer rider of a race how to ride, by the places
#   as they stand: plan the plan, plan_target the rider it is about, plan_order the
#   orders that follow.
# HOW: Sorts the riders by place. With one player the plan comes from a table by
#   the player's place; with two the third and fourth rider each take one plan,
#   about the player further behind; with three the fourth takes plan 1 about
#   the hindmost of them. Plan 1 gives orders 1 or 2 when the other rider is further than NEAR,
#   by which of the two leads. Plan 2 gives order 3, but with one player only to
#   a rider ahead of him.
# Entry: nothing. Exit: plan, plan_order and plan_target of the riders.
.section .text.ComputerPlanChoose, "ax", @progbits
.globl ComputerPlanChoose
ComputerPlanChoose:
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    addiu $sp, $sp, -0x48
    bne $t6, $zero, 52f
     li $t7, 0x1
    li $t8, 0x2
    li $t9, 0x3
    lui $v1, %hi(riders)
    sw $zero, 0x2C($sp)
    sw $t7, 0x30($sp)
    sw $t8, 0x34($sp)
    sw $t9, 0x38($sp)
    addiu $v1, $v1, %lo(riders)
    move $v0, $zero
    addiu $t4, $sp, 0x3C
    li $t3, 0x4
    li $a2, 0x60C
    slti $at, $v0, 0x4
1:
    beq $at, $zero, 7f
     move $a0, $v0
    subu $a1, $t3, $v0
    andi $t8, $a1, 0x1
    sll $t6, $v0, 2
    addiu $t7, $sp, 0x2C
    beq $t8, $zero, 3f
     addu $a3, $t6, $t7
    lw $t0, 0x0($a3)
    addiu $a0, $v0, 0x1
    multu $t0, $a2
    mflo $t9
    addu $t6, $v1, $t9
    lb $t7, 0x509($t6)
    multu $t0, $a2
    mflo $t8
    addu $t9, $v1, $t8
    lb $t6, 0x509($t9)
    nop
    slt $at, $t7, $t6
    beq $at, $zero, 2f
     nop
    sw $t0, 0x0($a3)
    sw $t0, 0x0($a3)
2:
    beq $a0, $t3, 7f
3:
     sll $t8, $a0, 2
    addiu $t9, $sp, 0x2C
    addu $a1, $t8, $t9
4:
    lw $t0, 0x0($a3)
    lw $a0, 0x0($a1)
    multu $t0, $a2
    mflo $t7
    addu $t6, $v1, $t7
    lb $t1, 0x509($t6)
    multu $a0, $a2
    mflo $t8
    addu $t9, $v1, $t8
    lb $t7, 0x509($t9)
    nop
    slt $at, $t7, $t1
    beq $at, $zero, 5f
     nop
    sw $a0, 0x0($a3)
    sw $t0, 0x0($a1)
    lw $t0, 0x0($a3)
    nop
    sll $t6, $t0, 2
    subu $t6, $t6, $t0
    sll $t6, $t6, 5
    addu $t6, $t6, $t0
    sll $t6, $t6, 2
    subu $t6, $t6, $t0
    sll $t6, $t6, 2
    addu $t8, $v1, $t6
    lb $t1, 0x509($t8)
    nop
5:
    lw $a0, 0x4($a1)
    nop
    multu $a0, $a2
    mflo $t9
    addu $t7, $v1, $t9
    lb $t6, 0x509($t7)
    nop
    slt $at, $t6, $t1
    beq $at, $zero, 6f
     nop
    sw $a0, 0x0($a3)
    sw $t0, 0x4($a1)
6:
    addiu $a1, $a1, 0x8
    bne $a1, $t4, 4b
     nop
7:
    addiu $v0, $v0, 0x1
    slti $at, $v0, 0x3
    bne $at, $zero, 1b
     slti $at, $v0, 0x4
    lui $t3, %hi(player_count)
    lbu $t3, %lo(player_count)($t3)
    li $t0, 0x1
    beq $t3, $t0, 8f
     move $v0, $t3
    li $t1, 0x2
    beq $v0, $t1, 28f
     li $t2, 0x3
    beq $v0, $t2, 38f
     nop
    b 40f
     nop
8:
    lb $a0, 0x509($v1)
    lw $t8, 0x2C($sp)
    bne $a0, $zero, 13f
     move $v0, $zero
    multu $t8, $a2
    lui $t1, %hi(computer_plans_player_first)
    addiu $t1, $t1, %lo(computer_plans_player_first)
    lui $t6, %hi(computer_plans_player_first)
    mflo $t9
    addu $t4, $v1, $t9
    lbu $t7, 0x4($t4)
    nop
    beq $t7, $zero, 9f
     lw $t8, 0x30($sp)
    lbu $t6, %lo(computer_plans_player_first)($t6)
    sb $zero, 0x52B($t4)
    move $v0, $t0
    sb $t6, 0x529($t4)
    lw $t8, 0x30($sp)
9:
    addu $t6, $t1, $v0
    multu $t8, $a2
    mflo $t9
    addu $a0, $v1, $t9
    lbu $t7, 0x4($a0)
    nop
    beq $t7, $zero, 10f
     lw $t9, 0x34($sp)
    lbu $t8, 0x0($t6)
    sb $zero, 0x52B($a0)
    addiu $v0, $v0, 0x1
    sb $t8, 0x529($a0)
    lw $t9, 0x34($sp)
10:
    lui $t1, %hi(computer_plans_player_first)
    multu $t9, $a2
    addiu $t1, $t1, %lo(computer_plans_player_first)
    addu $t8, $t1, $v0
    mflo $t7
    addu $a1, $v1, $t7
    lbu $t6, 0x4($a1)
    nop
    beq $t6, $zero, 11f
     lw $t7, 0x38($sp)
    lbu $t9, 0x0($t8)
    sb $zero, 0x52B($a1)
    addiu $v0, $v0, 0x1
    sb $t9, 0x529($a1)
    lw $t7, 0x38($sp)
11:
    addu $t9, $t1, $v0
    multu $t7, $a2
    mflo $t6
    addu $a3, $v1, $t6
    lbu $t8, 0x4($a3)
    nop
    beq $t8, $zero, 12f
     nop
    lbu $t7, 0x0($t9)
    sb $zero, 0x52B($a3)
    sb $t7, 0x529($a3)
12:
    lb $a0, 0x509($v1)
    move $v0, $zero
13:
    bne $t0, $a0, 18f
     li $t1, 0x2
    lw $t9, 0x34($sp)
    lw $t6, 0x38($sp)
    sll $t7, $t9, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 5
    addu $t7, $t7, $t9
    sll $t8, $t6, 2
    sll $t7, $t7, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 5
    subu $t7, $t7, $t9
    addu $t8, $t8, $t6
    lw $t9, 0x2C($sp)
    sll $t8, $t8, 2
    sll $t7, $t7, 2
    addu $a1, $v1, $t7
    subu $t8, $t8, $t6
    sll $t7, $t9, 2
    lw $t6, 0x30($sp)
    sll $t8, $t8, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 5
    addu $a3, $v1, $t8
    addu $t7, $t7, $t9
    sll $t8, $t6, 2
    sll $t7, $t7, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 5
    subu $t7, $t7, $t9
    sll $t7, $t7, 2
    addu $t8, $t8, $t6
    sll $t8, $t8, 2
    addu $t4, $v1, $t7
    lbu $t5, 0x4($t4)
    subu $t8, $t8, $t6
    sll $t8, $t8, 2
    beq $t5, $zero, 14f
     addu $a0, $v1, $t8
    lui $t6, %hi(computer_plans_player_second)
    lbu $t6, %lo(computer_plans_player_second)($t6)
    sb $zero, 0x52B($t4)
    move $v0, $t0
    sb $t6, 0x529($t4)
14:
    lbu $t8, 0x4($a0)
    lui $t1, %hi(computer_plans_player_second)
    beq $t8, $zero, 15f
     addiu $t1, $t1, %lo(computer_plans_player_second)
    addu $t9, $t1, $v0
    lbu $t7, 0x0($t9)
    sb $zero, 0x52B($a0)
    addiu $v0, $v0, 0x1
    sb $t7, 0x529($a0)
15:
    lbu $t6, 0x4($a1)
    lui $t1, %hi(computer_plans_player_second)
    beq $t6, $zero, 16f
     addiu $t1, $t1, %lo(computer_plans_player_second)
    addu $t8, $t1, $v0
    lbu $t9, 0x0($t8)
    sb $zero, 0x52B($a1)
    addiu $v0, $v0, 0x1
    sb $t9, 0x529($a1)
16:
    lbu $t7, 0x4($a3)
    addu $t6, $t1, $v0
    beq $t7, $zero, 17f
     nop
    lbu $t8, 0x0($t6)
    sb $zero, 0x52B($a3)
    sb $t8, 0x529($a3)
17:
    lb $a0, 0x509($v1)
    move $v0, $zero
    li $t1, 0x2
18:
    bne $t1, $a0, 23f
     li $t2, 0x3
    lw $t6, 0x34($sp)
    lw $t9, 0x38($sp)
    sll $t8, $t6, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 5
    addu $t8, $t8, $t6
    sll $t7, $t9, 2
    sll $t8, $t8, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 5
    subu $t8, $t8, $t6
    addu $t7, $t7, $t9
    lw $t6, 0x2C($sp)
    sll $t7, $t7, 2
    sll $t8, $t8, 2
    addu $a1, $v1, $t8
    subu $t7, $t7, $t9
    sll $t8, $t6, 2
    lw $t9, 0x30($sp)
    sll $t7, $t7, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 5
    addu $a3, $v1, $t7
    addu $t8, $t8, $t6
    sll $t7, $t9, 2
    sll $t8, $t8, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 5
    subu $t8, $t8, $t6
    sll $t8, $t8, 2
    addu $t7, $t7, $t9
    sll $t7, $t7, 2
    addu $t4, $v1, $t8
    lbu $t5, 0x4($t4)
    subu $t7, $t7, $t9
    sll $t7, $t7, 2
    beq $t5, $zero, 19f
     addu $a0, $v1, $t7
    lui $t9, %hi(computer_plans_player_third)
    lbu $t9, %lo(computer_plans_player_third)($t9)
    sb $zero, 0x52B($t4)
    move $v0, $t0
    sb $t9, 0x529($t4)
19:
    lbu $t7, 0x4($a0)
    lui $t2, %hi(computer_plans_player_third)
    beq $t7, $zero, 20f
     addiu $t2, $t2, %lo(computer_plans_player_third)
    addu $t6, $t2, $v0
    lbu $t8, 0x0($t6)
    sb $zero, 0x52B($a0)
    addiu $v0, $v0, 0x1
    sb $t8, 0x529($a0)
20:
    lbu $t9, 0x4($a1)
    lui $t2, %hi(computer_plans_player_third)
    beq $t9, $zero, 21f
     addiu $t2, $t2, %lo(computer_plans_player_third)
    addu $t7, $t2, $v0
    lbu $t6, 0x0($t7)
    sb $zero, 0x52B($a1)
    addiu $v0, $v0, 0x1
    sb $t6, 0x529($a1)
21:
    lbu $t8, 0x4($a3)
    addu $t9, $t2, $v0
    beq $t8, $zero, 22f
     nop
    lbu $t7, 0x0($t9)
    sb $zero, 0x52B($a3)
    sb $t7, 0x529($a3)
22:
    lb $a0, 0x509($v1)
    move $v0, $zero
    li $t2, 0x3
23:
    bne $t2, $a0, 40f
     nop
    lw $t9, 0x34($sp)
    lw $t6, 0x38($sp)
    sll $t7, $t9, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 5
    addu $t7, $t7, $t9
    sll $t8, $t6, 2
    sll $t7, $t7, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 5
    subu $t7, $t7, $t9
    addu $t8, $t8, $t6
    lw $t9, 0x2C($sp)
    sll $t8, $t8, 2
    sll $t7, $t7, 2
    addu $a1, $v1, $t7
    subu $t8, $t8, $t6
    sll $t7, $t9, 2
    lw $t6, 0x30($sp)
    sll $t8, $t8, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 5
    addu $a3, $v1, $t8
    addu $t7, $t7, $t9
    sll $t8, $t6, 2
    sll $t7, $t7, 2
    subu $t8, $t8, $t6
    sll $t8, $t8, 5
    subu $t7, $t7, $t9
    sll $t7, $t7, 2
    addu $t8, $t8, $t6
    sll $t8, $t8, 2
    addu $t4, $v1, $t7
    lbu $t5, 0x4($t4)
    subu $t8, $t8, $t6
    sll $t8, $t8, 2
    beq $t5, $zero, 24f
     addu $a0, $v1, $t8
    lui $t6, %hi(computer_plans_player_fourth)
    lbu $t6, %lo(computer_plans_player_fourth)($t6)
    sb $zero, 0x52B($t4)
    move $v0, $t0
    sb $t6, 0x529($t4)
24:
    lbu $t8, 0x4($a0)
    lui $t4, %hi(computer_plans_player_fourth)
    beq $t8, $zero, 25f
     addiu $t4, $t4, %lo(computer_plans_player_fourth)
    addu $t9, $t4, $v0
    lbu $t7, 0x0($t9)
    sb $zero, 0x52B($a0)
    addiu $v0, $v0, 0x1
    sb $t7, 0x529($a0)
25:
    lbu $t6, 0x4($a1)
    lui $t4, %hi(computer_plans_player_fourth)
    beq $t6, $zero, 26f
     addiu $t4, $t4, %lo(computer_plans_player_fourth)
    addu $t8, $t4, $v0
    lbu $t9, 0x0($t8)
    sb $zero, 0x52B($a1)
    addiu $v0, $v0, 0x1
    sb $t9, 0x529($a1)
26:
    lbu $t7, 0x4($a3)
    addu $t6, $t4, $v0
    beq $t7, $zero, 27f
     nop
    lbu $t8, 0x0($t6)
    sb $zero, 0x52B($a3)
    sb $t8, 0x529($a3)
27:
    b 40f
     nop
28:
    lb $v0, 0xB15($v1)
    lb $a0, 0x509($v1)
    li $t2, 0x3
    slt $at, $v0, $a0
    bne $at, $zero, 33f
     nop
    li $t2, 0x3
    bne $t2, $v0, 30f
     nop
    lb $t9, 0x172D($v1)
    lb $t7, 0x1121($v1)
    nop
    slt $at, $t9, $t7
    bne $at, $zero, 29f
     nop
    sb $t1, 0x1141($v1)
    b 32f
     sb $t0, 0x174D($v1)
29:
    sb $t0, 0x1141($v1)
    b 32f
     sb $t1, 0x174D($v1)
30:
    lb $t6, 0x172D($v1)
    lb $t8, 0x1121($v1)
    nop
    slt $at, $t6, $t8
    bne $at, $zero, 31f
     nop
    sb $t0, 0x1141($v1)
    b 32f
     sb $t1, 0x174D($v1)
31:
    sb $t1, 0x1141($v1)
    sb $t0, 0x174D($v1)
32:
    sb $t0, 0x1143($v1)
    b 40f
     sb $t0, 0x174F($v1)
33:
    bne $t2, $a0, 35f
     nop
    lb $t9, 0x172D($v1)
    lb $t7, 0x1121($v1)
    nop
    slt $at, $t9, $t7
    bne $at, $zero, 34f
     nop
    sb $t1, 0x1141($v1)
    b 37f
     sb $t0, 0x174D($v1)
34:
    sb $t0, 0x1141($v1)
    b 37f
     sb $t1, 0x174D($v1)
35:
    lb $t6, 0x172D($v1)
    lb $t8, 0x1121($v1)
    nop
    slt $at, $t6, $t8
    bne $at, $zero, 36f
     nop
    sb $t0, 0x1141($v1)
    b 37f
     sb $t1, 0x174D($v1)
36:
    sb $t1, 0x1141($v1)
    sb $t0, 0x174D($v1)
37:
    sb $zero, 0x1143($v1)
    sb $zero, 0x174F($v1)
    b 40f
     nop
38:
    sb $zero, 0x174F($v1)
    lb $t9, 0x174F($v1)
    sb $t0, 0x174D($v1)
    multu $t9, $a2
    lb $t8, 0xB15($v1)
    mflo $t7
    addu $t6, $v1, $t7
    lb $v0, 0x509($t6)
    nop
    slt $at, $v0, $t8
    beq $at, $zero, 39f
     nop
    sb $t0, 0x174F($v1)
    lb $t9, 0x174F($v1)
    nop
    sll $t7, $t9, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 5
    addu $t7, $t7, $t9
    sll $t7, $t7, 2
    subu $t7, $t7, $t9
    sll $t7, $t7, 2
    addu $t6, $v1, $t7
    lb $v0, 0x509($t6)
    nop
39:
    lb $t8, 0x1121($v1)
    nop
    slt $at, $v0, $t8
    beq $at, $zero, 40f
     nop
    sb $t1, 0x174F($v1)
40:
    lui $a0, %hi(riders)
    lui $t5, %hi(frame_counter)
    addiu $t5, $t5, %lo(frame_counter)
    addiu $a0, $a0, %lo(riders)
    li $t4, 0x5
41:
    lbu $t9, 0x4($a0)
    nop
    beq $t9, $zero, 51f
     nop
    lb $v0, 0x529($a0)
    nop
    beq $v0, $zero, 42f
     nop
    beq $v0, $t0, 43f
     nop
    beq $v0, $t1, 46f
     nop
    b 50f
     lbu $t8, 0x10($a0)
42:
    b 49f
     sb $zero, 0x52A($a0)
43:
    lb $t7, 0x52B($a0)
    sb $zero, 0x52A($a0)
    multu $t7, $a2
    lw $t9, 0x1C($a0)
    lui $at, 0x380                       # 0x03800000
    mflo $t6
    addu $a1, $v1, $t6
    lw $t8, 0x1C($a1)
    lw $t7, 0x24($a1)
    lw $t6, 0x24($a0)
    subu $v0, $t8, $t9
    slt $at, $v0, $at
    beq $at, $zero, 44f
     subu $a3, $t7, $t6
    lui $at, 0xFC80                      # 0xFC800001
    ori $at, $at, 0x1
    slt $at, $v0, $at
    bne $at, $zero, 44f
     lui $at, 0x380                       # 0x03800000
    slt $at, $a3, $at
    beq $at, $zero, 44f
     lui $at, 0xFC80                      # 0xFC800001
    ori $at, $at, 0x1
    slt $at, $a3, $at
    beq $at, $zero, 49f
     nop
44:
    lb $t8, 0x509($a1)
    lb $t9, 0x509($a0)
    nop
    slt $at, $t8, $t9
    beq $at, $zero, 45f
     nop
    b 49f
     sb $t0, 0x52A($a0)
45:
    b 49f
     sb $t1, 0x52A($a0)
46:
    bne $t0, $t3, 48f
     nop
    lb $t7, 0x509($v1)
    lb $t6, 0x509($a0)
    nop
    slt $at, $t7, $t6
    beq $at, $zero, 47f
     nop
    b 49f
     sb $zero, 0x52A($a0)
47:
    b 49f
     sb $t2, 0x52A($a0)
48:
    sb $t2, 0x52A($a0)
49:
    lbu $t8, 0x10($a0)
50:
    nop
    bne $t4, $t8, 51f
     nop
    sb $zero, 0x52A($a0)
51:
    addiu $a0, $a0, 0x60C
    bne $a0, $t5, 41b
     nop
52:
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 8007BB08 ComputerMarkCheck
# WHAT IT DOES: Sees whether a computer rider has come up to a mark on the
#   course, and tells it what to do there.
# HOW: Goes through the course's marks. One whose cell the rider is on, or up to
#   two short of, and that is not done yet, is turned into the mark's own axes; the
#   rider has reached it when it stands less than MARK_REACH in front. Each mark
#   is done once: marks_done keeps a bit for it, cleared by bit 12 of flags.
# Entry: the rider. Exit: mark_reached 1 when a mark was reached, else 0; mark_deed the
#   deed.
.section .text.ComputerMarkCheck, "ax", @progbits
.globl ComputerMarkCheck
ComputerMarkCheck:
    addiu $sp, $sp, -0x88
    sw $ra, 0x44($sp)
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $t6, 0x2FC($a0)
    move $s0, $a0
    andi $t7, $t6, 0x1000
    beq $t7, $zero, 1f
     lui $t8, %hi(course)
    sw $zero, 0x51C($a0)
1:
    sb $zero, 0x524($s0)
    lh $t8, %lo(course)($t8)
    lui $v0, %hi(computer_marks)
    sll $t9, $t8, 2
    addu $v0, $v0, $t9
    lw $s3, %lo(computer_marks)($v0)
    move $s4, $zero
    addiu $fp, $sp, 0x78
    addiu $s7, $sp, 0x7C
    li $s6, -0x1
2:
    lh $a0, 0x0($s3)
    li $t1, 0x1
    beq $s6, $a0, 5f
     lw $ra, 0x44($sp)
    lw $t2, 0x51C($s0)
    sllv $s5, $t1, $s4
    and $t3, $t2, $s5
    bne $t3, $zero, 3f
     nop
    lh $v0, 0x502($s0)
    addiu $t4, $a0, -0x3
    slt $at, $a0, $v0
    bne $at, $zero, 3f
     slt $at, $t4, $v0
    beq $at, $zero, 3f
     move $a1, $s7
    addiu $t5, $sp, 0x6A
    sw $t5, 0x10($sp)
    move $a2, $fp
    jal SegmentCornerGet
     addiu $a3, $sp, 0x74
    lw $t6, 0x1C($s0)
    lw $t7, 0x7C($sp)
    lw $t1, 0x78($sp)
    subu $t8, $t6, $t7
    sw $t8, 0x7C($sp)
    lw $t9, 0x20($s0)
    lh $a0, 0x6A($sp)
    subu $t2, $t9, $t1
    sw $t2, 0x78($sp)
    lw $t3, 0x24($s0)
    lw $t4, 0x74($sp)
    subu $a0, $zero, $a0
    sll $t6, $a0, 16
    subu $t5, $t3, $t4
    sw $t5, 0x74($sp)
    jal Sine
     sra $a0, $t6, 16
    lh $a0, 0x6A($sp)
    move $s1, $v0
    subu $a0, $zero, $a0
    sll $t8, $a0, 16
    jal Cosine
     sra $a0, $t8, 16
    lw $a3, 0x7C($sp)
    sra $a0, $s1, 31
    nor $a0, $a0, $zero
    sltiu $at, $s1, 0x1
    move $s2, $v0
    addu $a0, $a0, $at
    subu $a1, $zero, $s1
    jal __ll_mul
     sra $a2, $a3, 31
    lw $a3, 0x74($sp)
    sw $v0, 0x58($sp)
    sw $v1, 0x5C($sp)
    move $a1, $s2
    sra $a0, $s2, 31
    jal __ll_mul
     sra $a2, $a3, 31
    lw $t3, 0x5C($sp)
    lw $t2, 0x58($sp)
    addu $a1, $v1, $t3
    sltu $at, $a1, $t3
    addu $a0, $at, $v0
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t2
    lui $at, 0x60                        # 0x00600000
    slt $at, $v1, $at
    beq $at, $zero, 3f
     sw $v1, 0x74($sp)
    blez $v1, 3f
     sw $v1, 0x74($sp)
    lw $t4, 0x51C($s0)
    li $t6, 0x1
    or $t5, $t4, $s5
    sw $t5, 0x51C($s0)
    sb $t6, 0x524($s0)
    lh $t7, 0x2($s3)
    b 4f
     sb $t7, 0x527($s0)
3:
    addiu $s4, $s4, 0x1
    b 2b
     addiu $s3, $s3, 0x4
4:
    lw $ra, 0x44($sp)
5:
    lw $s0, 0x20($sp)
    lw $s1, 0x24($sp)
    lw $s2, 0x28($sp)
    lw $s3, 0x2C($sp)
    lw $s4, 0x30($sp)
    lw $s5, 0x34($sp)
    lw $s6, 0x38($sp)
    lw $s7, 0x3C($sp)
    lw $fp, 0x40($sp)
    jr $ra
     addiu $sp, $sp, 0x88

# @routine 8007BCFC ComputerLaneFollow
# WHAT IT DOES: Gives how far to the side of the course's middle a computer
#   rider should keep at a cell, moving there step by step.
# HOW: Reads the lane's table and lets lane_offset follow by at most SIDE_STEP. Course
#   7 has four fixed lanes instead.
# Entry: the lane 0 to 3, the cell, the rider's number. Exit: the offset; lane_offset.
.section .text.ComputerLaneFollow, "ax", @progbits
.globl ComputerLaneFollow
ComputerLaneFollow:
    lui $v0, %hi(course)
    lh $v0, %lo(course)($v0)
    li $at, 0x7
    bne $v0, $at, 4f
     move $a3, $a1
    bne $a0, $zero, 1f
     li $at, 0x1
    jr $ra
     lui $v0, 0xFFF4                      # 0xFFF40000
1:
    bne $a0, $at, 2f
     li $at, 0x2
    jr $ra
     lui $v0, 0xC                         # 0x000C0000
    li $at, 0x2
2:
    bne $a0, $at, 3f
     li $at, 0x3
    jr $ra
     lui $v0, 0xFFDC                      # 0xFFDC0000
    li $at, 0x3
3:
    bne $a0, $at, 5f
     sll $t4, $a2, 2
    jr $ra
     lui $v0, 0x24                        # 0x00240000
4:
    sll $t4, $a2, 2
5:
    sll $t7, $v0, 4
    sll $t8, $a0, 2
    subu $t4, $t4, $a2
    addu $t9, $t7, $t8
    lui $v1, %hi(lane_offsets)
    sll $t4, $t4, 5
    addu $v1, $v1, $t9
    addu $t4, $t4, $a2
    lw $v1, %lo(lane_offsets)($v1)
    sll $t4, $t4, 2
    subu $t4, $t4, $a2
    lui $t5, %hi(riders)
    addiu $t5, $t5, %lo(riders)
    sll $t4, $t4, 2
    addu $t2, $v1, $a3
    lb $a1, 0x0($t2)
    addu $t0, $t4, $t5
    lw $t1, 0x520($t0)
    lui $at, 0x6                         # 0x00060001
    sll $t3, $a1, 18
    ori $at, $at, 0x1
    subu $a1, $t3, $t1
    slt $at, $a1, $at
    bne $at, $zero, 6f
     lui $v0, 0xFFFA                      # 0xFFFA0000
    lui $a1, 0x6                         # 0x00060000
6:
    slt $at, $a1, $v0
    beq $at, $zero, 7f
     nop
    move $a1, $v0
7:
    addu $v0, $t1, $a1
    sw $v0, 0x520($t0)
    jr $ra
     nop

# @routine 8007BDE4 ComputerLaneOffset
# WHAT IT DOES: Gives how far to the side of the course's middle a lane lies at
#   a cell.
# HOW: As ComputerLaneFollow, at once.
# Entry: the lane 0 to 3, the cell. Exit: the offset.
.section .text.ComputerLaneOffset, "ax", @progbits
.globl ComputerLaneOffset
ComputerLaneOffset:
    lui $v1, %hi(course)
    lh $v1, %lo(course)($v1)
    li $at, 0x7
    bne $v1, $at, 4f
     move $a2, $a1
    bne $a0, $zero, 1f
     li $at, 0x1
    jr $ra
     lui $v0, 0xFFF4                      # 0xFFF40000
1:
    bne $a0, $at, 2f
     li $at, 0x2
    jr $ra
     lui $v0, 0xC                         # 0x000C0000
    li $at, 0x2
2:
    bne $a0, $at, 3f
     li $at, 0x3
    jr $ra
     lui $v0, 0xFFDC                      # 0xFFDC0000
    li $at, 0x3
3:
    bne $a0, $at, 5f
     sll $t7, $v1, 4
    jr $ra
     lui $v0, 0x24                        # 0x00240000
4:
    sll $t7, $v1, 4
5:
    sll $t8, $a0, 2
    addu $t9, $t7, $t8
    lui $a1, %hi(lane_offsets)
    addu $a1, $a1, $t9
    lw $a1, %lo(lane_offsets)($a1)
    nop
    addu $t0, $a1, $a2
    lb $v0, 0x0($t0)
    nop
    sll $t1, $v0, 18
    move $v0, $t1
    jr $ra
     nop
