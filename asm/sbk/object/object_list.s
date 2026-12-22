# The object list: the pool objects come from, the list that runs them in
# order of priority, and the budgets that keep one kind from taking them all.

.set noreorder
.set noat
.set nomacro

# @routine 80070EC0 ObjectListInit
# WHAT IT DOES: Empties the object list and shares the pool out for the coming
#   scene: menus may use all of it for one kind, a race splits it.
# HOW: Every object goes back on the free stack, then the budgets are set from
#   the scene's kind.
# Entry: mode 0 menus, 1 a race, 2 a race with one busy kind. Exit: nothing.
.section .text.ObjectListInit, "ax", @progbits
.globl ObjectListInit
ObjectListInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $at, %hi(object_list_head+0x4)
    sw $a0, 0x18($sp)
    jal DrawListsEmpty
     sw $zero, %lo(object_list_head+0x4)($at)
    lui $v1, %hi(object_free_stack)
    lui $v0, %hi(object_pool)
    lui $a1, %hi(object_pool+0x118)
    lui $a2, %hi(object_pool+0x230)
    lui $a0, %hi(object_pool+0x348)
    lui $a3, %hi(object_free_stack+0x348)
    lw $t0, 0x18($sp)
    addiu $a3, $a3, %lo(object_free_stack+0x348)
    addiu $a0, $a0, %lo(object_pool+0x348)
    addiu $a2, $a2, %lo(object_pool+0x230)
    addiu $a1, $a1, %lo(object_pool+0x118)
    addiu $v0, $v0, %lo(object_pool)
    addiu $v1, $v1, %lo(object_free_stack)
1:
    sw $a0, 0xC($v1)
    addiu $a0, $a0, 0x460
    sw $a1, 0x4($v1)
    sw $a2, 0x8($v1)
    sw $v0, 0x0($v1)
    addiu $v0, $v0, 0x460
    addiu $a2, $a2, 0x460
    addiu $a1, $a1, 0x460
    sh $zero, -0x332($v0)
    sh $zero, -0x334($v0)
    sh $zero, -0x21A($v0)
    sh $zero, -0x21C($v0)
    sh $zero, -0x102($v0)
    sh $zero, -0x104($v0)
    addiu $v1, $v1, 0x10
    sh $zero, -0x44A($v0)
    bne $a0, $a3, 1b
     sh $zero, -0x44C($v0)
    li $v0, 0xD8
    lui $at, %hi(object_free_count)
    beq $t0, $zero, 2f
     sh $v0, %lo(object_free_count)($at)
    li $at, 0x1
    beq $t0, $at, 3f
     li $v0, 0x6
    li $at, 0x2
    beq $t0, $at, 4f
     li $t9, 0x18
    b 6f
     lw $ra, 0x14($sp)
2:
    lui $at, %hi(object_budget_1)
    sh $zero, %lo(object_budget_1)($at)
    lui $at, %hi(object_budget_2)
    sh $zero, %lo(object_budget_2)($at)
    lui $at, %hi(object_budget_3)
    sh $zero, %lo(object_budget_3)($at)
    lui $at, %hi(object_budget_4)
    sh $zero, %lo(object_budget_4)($at)
    lui $at, %hi(object_budget_5)
    sh $zero, %lo(object_budget_5)($at)
    lui $at, %hi(object_budget_6)
    sh $zero, %lo(object_budget_6)($at)
    lui $at, %hi(object_budget_0)
    b 5f
     sh $v0, %lo(object_budget_0)($at)
3:
    lui $at, %hi(object_budget_1)
    sh $v0, %lo(object_budget_1)($at)
    lui $at, %hi(object_budget_2)
    sh $v0, %lo(object_budget_2)($at)
    lui $at, %hi(object_budget_3)
    sh $v0, %lo(object_budget_3)($at)
    lui $at, %hi(object_budget_4)
    sh $v0, %lo(object_budget_4)($at)
    lui $at, %hi(object_budget_0)
    li $t6, 0x64
    sh $t6, %lo(object_budget_0)($at)
    lui $at, %hi(object_budget_5)
    li $t7, 0x4C
    sh $t7, %lo(object_budget_5)($at)
    lui $at, %hi(object_budget_6)
    li $t8, 0x10
    b 5f
     sh $t8, %lo(object_budget_6)($at)
4:
    lui $at, %hi(object_budget_1)
    sh $t9, %lo(object_budget_1)($at)
    lui $at, %hi(object_budget_2)
    sh $zero, %lo(object_budget_2)($at)
    lui $at, %hi(object_budget_3)
    sh $zero, %lo(object_budget_3)($at)
    lui $at, %hi(object_budget_4)
    sh $zero, %lo(object_budget_4)($at)
    lui $at, %hi(object_budget_0)
    li $t1, 0x64
    sh $t1, %lo(object_budget_0)($at)
    lui $at, %hi(object_budget_5)
    li $t2, 0x4C
    sh $t2, %lo(object_budget_5)($at)
    lui $at, %hi(object_budget_6)
    li $t3, 0x10
    sh $t3, %lo(object_budget_6)($at)
5:
    lw $ra, 0x14($sp)
6:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8007105C ObjectsRun
# WHAT IT DOES: Runs every object once.
# HOW: From the head of the list on; an object may free itself, since its next
#   is read after it ran and stays in place.
# Entry: nothing. Exit: nothing.
.section .text.ObjectsRun, "ax", @progbits
.globl ObjectsRun
ObjectsRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lui $t6, %hi(object_list_head+0x4)
    lw $s0, %lo(object_list_head+0x4)($t6)
    lui $s1, %hi(object_running)
    addiu $s1, $s1, %lo(object_running)
    sw $ra, 0x1C($sp)
    beq $s0, $zero, 2f
     sw $s0, 0x0($s1)
1:
    sh $zero, 0x14($s0)
    lw $s0, 0x0($s1)
    nop
    lw $t9, 0x8($s0)
    move $a0, $s0
    jalr $t9
     nop
    lw $t7, 0x0($s1)
    nop
    lw $s0, 0x4($t7)
    nop
    bne $s0, $zero, 1b
     sw $s0, 0x0($s1)
2:
    lw $ra, 0x1C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800710CC ObjectsRunFirstHalf
# WHAT IT DOES: Runs the objects down to a priority, the first half of a frame.
# HOW: The list is kept highest first. Stops at the first object below it and leaves the place for
#   ObjectsRunSecondHalf to go on from.
# Entry: last, the lowest priority to run. Exit: nothing.
.section .text.ObjectsRunFirstHalf, "ax", @progbits
.globl ObjectsRunFirstHalf
ObjectsRunFirstHalf:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lui $t6, %hi(object_list_head+0x4)
    lw $s0, %lo(object_list_head+0x4)($t6)
    lui $s1, %hi(object_running)
    addiu $s1, $s1, %lo(object_running)
    sw $s2, 0x20($sp)
    move $s2, $a0
    sw $ra, 0x24($sp)
    beq $s0, $zero, 2f
     sw $s0, 0x0($s1)
1:
    sh $zero, 0x14($s0)
    lw $s0, 0x0($s1)
    nop
    lhu $t7, 0xE($s0)
    nop
    slt $at, $t7, $s2
    bne $at, $zero, 3f
     lw $ra, 0x24($sp)
    lw $t9, 0x8($s0)
    move $a0, $s0
    jalr $t9
     nop
    lw $t8, 0x0($s1)
    nop
    lw $s0, 0x4($t8)
    nop
    bne $s0, $zero, 1b
     sw $s0, 0x0($s1)
2:
    lw $ra, 0x24($sp)
3:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 8007115C ObjectsRunSecondHalf
# WHAT IT DOES: Runs the objects ObjectsRunFirstHalf left, the second half of a frame.
# HOW: From the place it stopped at to the end.
# Entry: nothing. Exit: nothing.
.section .text.ObjectsRunSecondHalf, "ax", @progbits
.globl ObjectsRunSecondHalf
ObjectsRunSecondHalf:
    addiu $sp, $sp, -0x20
    sw $s1, 0x18($sp)
    lui $s1, %hi(object_running)
    addiu $s1, $s1, %lo(object_running)
    sw $s0, 0x14($sp)
    lw $s0, 0x0($s1)
    sw $ra, 0x1C($sp)
    beq $s0, $zero, 2f
     lw $ra, 0x1C($sp)
1:
    sh $zero, 0x14($s0)
    lw $s0, 0x0($s1)
    nop
    lw $t9, 0x8($s0)
    move $a0, $s0
    jalr $t9
     nop
    lw $t6, 0x0($s1)
    nop
    lw $s0, 0x4($t6)
    nop
    bne $s0, $zero, 1b
     sw $s0, 0x0($s1)
    lw $ra, 0x1C($sp)
2:
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800711C8 ObjectNothing
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.ObjectNothing, "ax", @progbits
.globl ObjectNothing
ObjectNothing:
    jr $ra
     nop

# @routine 800711D0 ObjectMakeRaw
# WHAT IT DOES: Makes an object and puts it on the list, its work left as the
#   last owner had it.
# HOW: Pays for it from its pool's budget, takes the top of the free stack and
#   links it in after the last object of its priority or higher.
# Entry: update, the routine to run it; pool, 0 to 6 in the low byte; its
#   priority. Exit: the object, or NULL when the budget or the pool is spent.
# @table 800E1550 ObjectMakeRaw_table
.section .text.ObjectMakeRaw, "ax", @progbits
.globl ObjectMakeRaw
ObjectMakeRaw:
    andi $t7, $a1, 0xFFFF
    andi $t8, $t7, 0xFF
    sw $a1, 0x4($sp)
    sltiu $at, $t8, 0x7
    beq $at, $zero, 15f
     move $a1, $t7
    sll $t8, $t8, 2
    lui $at, %hi(ObjectMakeRaw_table)
    addu $at, $at, $t8
    lw $t8, %lo(ObjectMakeRaw_table)($at)
    nop
    jr $t8
     nop
1:
    lui $v1, %hi(object_budget_0)
    addiu $v1, $v1, %lo(object_budget_0)
    lhu $v0, 0x0($v1)
    nop
    bne $v0, $zero, 2f
     addiu $t9, $v0, -0x1
    jr $ra
     move $v0, $zero
2:
    b 16f
     sh $t9, 0x0($v1)
3:
    lui $v1, %hi(object_budget_1)
    addiu $v1, $v1, %lo(object_budget_1)
    lhu $v0, 0x0($v1)
    nop
    bne $v0, $zero, 4f
     addiu $t2, $v0, -0x1
    jr $ra
     move $v0, $zero
    addiu $t2, $v0, -0x1
4:
    b 16f
     sh $t2, 0x0($v1)
5:
    lui $v1, %hi(object_budget_2)
    addiu $v1, $v1, %lo(object_budget_2)
    lhu $v0, 0x0($v1)
    nop
    bne $v0, $zero, 6f
     addiu $t3, $v0, -0x1
    jr $ra
     move $v0, $zero
    addiu $t3, $v0, -0x1
6:
    b 16f
     sh $t3, 0x0($v1)
7:
    lui $v1, %hi(object_budget_3)
    addiu $v1, $v1, %lo(object_budget_3)
    lhu $v0, 0x0($v1)
    nop
    bne $v0, $zero, 8f
     addiu $t4, $v0, -0x1
    jr $ra
     move $v0, $zero
    addiu $t4, $v0, -0x1
8:
    b 16f
     sh $t4, 0x0($v1)
9:
    lui $v1, %hi(object_budget_4)
    addiu $v1, $v1, %lo(object_budget_4)
    lhu $v0, 0x0($v1)
    nop
    bne $v0, $zero, 10f
     addiu $t5, $v0, -0x1
    jr $ra
     move $v0, $zero
    addiu $t5, $v0, -0x1
10:
    b 16f
     sh $t5, 0x0($v1)
11:
    lui $v1, %hi(object_budget_5)
    addiu $v1, $v1, %lo(object_budget_5)
    lhu $v0, 0x0($v1)
    nop
    bne $v0, $zero, 12f
     addiu $t6, $v0, -0x1
    jr $ra
     move $v0, $zero
    addiu $t6, $v0, -0x1
12:
    b 16f
     sh $t6, 0x0($v1)
13:
    lui $v1, %hi(object_budget_6)
    addiu $v1, $v1, %lo(object_budget_6)
    lhu $v0, 0x0($v1)
    nop
    bne $v0, $zero, 14f
     addiu $t7, $v0, -0x1
    jr $ra
     move $v0, $zero
    addiu $t7, $v0, -0x1
14:
    b 16f
     sh $t7, 0x0($v1)
15:
    jr $ra
     move $v0, $zero
16:
    lui $t0, %hi(object_free_count)
    addiu $t0, $t0, %lo(object_free_count)
    lhu $v0, 0x0($t0)
    nop
    bne $v0, $zero, 17f
     addiu $t8, $v0, -0x1
    jr $ra
     move $v0, $zero
    addiu $t8, $v0, -0x1
17:
    lui $t1, %hi(object_list_head)
    andi $t9, $t8, 0xFFFF
    addiu $a3, $t1, %lo(object_list_head)
    sh $t8, 0x0($t0)
    sll $t2, $t9, 2
    lui $v1, %hi(object_free_stack)
    lw $t3, 0x4($a3)
    addu $v1, $v1, $t2
    lw $v1, %lo(object_free_stack)($v1)
    beq $t3, $zero, 19f
     li $t7, 0x1
    lui $t4, %hi(object_list_head)
    addiu $t4, $t4, %lo(object_list_head)
    lw $v0, 0x4($t4)
    nop
18:
    lhu $t5, 0xE($v0)
    nop
    slt $at, $t5, $a2
    bne $at, $zero, 19f
     nop
    move $a3, $v0
    lw $v0, 0x4($v0)
    nop
    bne $v0, $zero, 18b
     nop
19:
    sw $a3, 0x0($v1)
    lw $t6, 0x4($a3)
    nop
    sw $t6, 0x4($v1)
    lw $v0, 0x4($a3)
    nop
    beq $v0, $zero, 20f
     nop
    sw $v1, 0x0($v0)
20:
    sw $v1, 0x4($a3)
    sh $t7, 0x16($v1)
    sw $a0, 0x8($v1)
    sh $a1, 0xC($v1)
    sh $a2, 0xE($v1)
    move $v0, $v1
    jr $ra
     nop
.section .rodata.ObjectMakeRaw_table, "a", @progbits
ObjectMakeRaw_table:
    .word 1b
    .word 3b
    .word 5b
    .word 7b
    .word 9b
    .word 11b
    .word 13b

# @routine 80071664 ObjectMakeWithArg
# WHAT IT DOES: Makes an object with its work cleared and a word from its maker.
# HOW: ObjectMake, then arg.
# Entry: as ObjectMake, and arg. Exit: the object, or NULL.
.section .text.ObjectMakeWithArg, "ax", @progbits
.globl ObjectMakeWithArg
ObjectMakeWithArg:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    andi $t6, $a1, 0xFFFF
    move $a1, $t6
    jal ObjectMake
     sw $a3, 0x24($sp)
    beq $v0, $zero, 1f
     move $v1, $v0
    lw $t7, 0x24($sp)
    nop
    sh $t7, 0x10($v0)
1:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     move $v0, $v1

# @routine 800716E4 ObjectFree
# WHAT IT DOES: Takes an object off the list and gives it back.
# HOW: Unlinks it, pushes it on the free stack and refunds its pool's budget.
# Entry: the object. Exit: nothing.
# @table 800E1588 ObjectFree_table
.section .text.ObjectFree, "ax", @progbits
.globl ObjectFree
ObjectFree:
    lw $t6, 0x4($a0)
    lw $t7, 0x0($a0)
    sh $zero, 0x16($a0)
    sw $t6, 0x4($t7)
    lw $v0, 0x4($a0)
    lui $a1, %hi(object_free_count)
    beq $v0, $zero, 1f
     addiu $a1, $a1, %lo(object_free_count)
    lw $t8, 0x0($a0)
    nop
    sw $t8, 0x0($v0)
1:
    lhu $v0, 0x0($a1)
    lui $at, %hi(object_free_stack)
    sll $t9, $v0, 2
    addu $at, $at, $t9
    sw $a0, %lo(object_free_stack)($at)
    addiu $t0, $v0, 0x1
    sh $t0, 0x0($a1)
    lhu $t1, 0xC($a0)
    nop
    andi $t2, $t1, 0xFF
    sltiu $at, $t2, 0x7
    beq $at, $zero, 9f
     sll $t3, $t2, 2
    lui $at, %hi(ObjectFree_table)
    addu $at, $at, $t3
    lw $t3, %lo(ObjectFree_table)($at)
    nop
    jr $t3
     nop
2:
    lui $v0, %hi(object_budget_0)
    addiu $v0, $v0, %lo(object_budget_0)
    lhu $t4, 0x0($v0)
    nop
    addiu $t5, $t4, 0x1
    jr $ra
     sh $t5, 0x0($v0)
3:
    lui $v0, %hi(object_budget_1)
    addiu $v0, $v0, %lo(object_budget_1)
    lhu $t6, 0x0($v0)
    nop
    addiu $t7, $t6, 0x1
    jr $ra
     sh $t7, 0x0($v0)
4:
    lui $v0, %hi(object_budget_2)
    addiu $v0, $v0, %lo(object_budget_2)
    lhu $t8, 0x0($v0)
    nop
    addiu $t9, $t8, 0x1
    jr $ra
     sh $t9, 0x0($v0)
5:
    lui $v0, %hi(object_budget_3)
    addiu $v0, $v0, %lo(object_budget_3)
    lhu $t0, 0x0($v0)
    nop
    addiu $t1, $t0, 0x1
    jr $ra
     sh $t1, 0x0($v0)
6:
    lui $v0, %hi(object_budget_4)
    addiu $v0, $v0, %lo(object_budget_4)
    lhu $t2, 0x0($v0)
    nop
    addiu $t3, $t2, 0x1
    jr $ra
     sh $t3, 0x0($v0)
7:
    lui $v0, %hi(object_budget_5)
    addiu $v0, $v0, %lo(object_budget_5)
    lhu $t4, 0x0($v0)
    nop
    addiu $t5, $t4, 0x1
    jr $ra
     sh $t5, 0x0($v0)
8:
    lui $v0, %hi(object_budget_6)
    addiu $v0, $v0, %lo(object_budget_6)
    lhu $t6, 0x0($v0)
    nop
    addiu $t7, $t6, 0x1
    sh $t7, 0x0($v0)
9:
    jr $ra
     nop
.section .rodata.ObjectFree_table, "a", @progbits
ObjectFree_table:
    .word 2b
    .word 3b
    .word 4b
    .word 5b
    .word 6b
    .word 7b
    .word 8b

# @routine 80071824 ObjectSetUpdate
# WHAT IT DOES: Changes what an object does from the next frame on.
# HOW: Sets its update.
# Entry: the object, its new routine. Exit: nothing.
.section .text.ObjectSetUpdate, "ax", @progbits
.globl ObjectSetUpdate
ObjectSetUpdate:
    jr $ra
     sw $a1, 0x8($a0)
