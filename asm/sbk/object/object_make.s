# The two makers of objects that go with object_list.c: one that clears the
# new object's work, one that leaves it and passes a word along.

.set noreorder
.set noat
.set nomacro

# @routine 80071408 ObjectMake
# WHAT IT DOES: Makes an object with its work cleared and puts it on the list.
# HOW: As ObjectMakeRaw: pays from the pool's budget, takes the top of the free
#   stack, links it in after the last object of its priority or higher. Then
#   writes 0 over all of its work. When the budget is paid but the free stack
#   is empty the budget stays paid.
# Entry: update, the routine to run it; pool, 0 to 6 in the low byte; its
#   priority. Exit: the object, or NULL when the budget or the pool is spent.
# @table 800E156C ObjectMake_table
.section .text.ObjectMake, "ax", @progbits
.globl ObjectMake
ObjectMake:
    andi $t7, $a1, 0xFFFF
    andi $t8, $t7, 0xFF
    sw $a1, 0x4($sp)
    sltiu $at, $t8, 0x7
    beq $at, $zero, 15f
     move $a1, $t7
    sll $t8, $t8, 2
    lui $at, %hi(ObjectMake_table)
    addu $at, $at, $t8
    lw $t8, %lo(ObjectMake_table)($at)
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
    sw $a0, 0x8($v1)
    sh $a1, 0xC($v1)
    sh $a2, 0xE($v1)
    sh $t7, 0x16($v1)
    move $v0, $zero
21:
    sll $t8, $v0, 2
    addiu $v0, $v0, 0x1
    andi $t2, $v0, 0xFFFF
    sltiu $at, $t2, 0x40
    addu $t9, $v1, $t8
    sw $zero, 0x18($t9)
    bne $at, $zero, 21b
     move $v0, $t2
    move $v0, $v1
    jr $ra
     nop
.section .rodata.ObjectMake_table, "a", @progbits
ObjectMake_table:
    .word 1b
    .word 3b
    .word 5b
    .word 7b
    .word 9b
    .word 11b
    .word 13b

# @routine 800716A4 ObjectMakeRawWithArg
# WHAT IT DOES: Makes an object with a word from its maker, its work left as the
#   last owner had it.
# HOW: ObjectMakeRaw, then arg.
# Entry: as ObjectMakeRaw, and arg. Exit: the object, or NULL.
.section .text.ObjectMakeRawWithArg, "ax", @progbits
.globl ObjectMakeRawWithArg
ObjectMakeRawWithArg:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sw $a1, 0x1C($sp)
    andi $t6, $a1, 0xFFFF
    move $a1, $t6
    jal ObjectMakeRaw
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
