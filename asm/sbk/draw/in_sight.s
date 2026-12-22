# Whether a point of the course is near enough to a view to matter.

.set noreorder
.set noat
.set nomacro

# @routine 80048E60 ViewAnyNear
# WHAT IT DOES: Tells whether a point is near any of the views, for things that
#   rest while nobody is about.
# HOW: Compares x and z with each view in use, a square of 0x6000000 each way.
# Entry: the point. Exit: 1 near, 0 not.
.section .text.ViewAnyNear, "ax", @progbits
.globl ViewAnyNear
ViewAnyNear:
    lui $t6, %hi(menu_mode)
    lbu $t6, %lo(menu_mode)($t6)
    li $at, 0x2
    bne $t6, $at, 1f
     lui $t7, %hi(views)
    jr $ra
     li $v0, 0x1
1:
    lb $t7, %lo(views)($t7)
    lui $t0, %hi(views+0xB0)
    beq $t7, $zero, 2f
     lui $v1, %hi(cameras+0x18)
    lw $v1, %lo(cameras+0x18)($v1)
    lw $t8, 0x0($a0)
    lui $a2, 0x600                       # 0x06000000
    subu $a1, $v1, $t8
    slt $at, $a1, $a2
    beq $at, $zero, 2f
     lui $a3, 0xFA00                      # 0xFA000001
    ori $a3, $a3, 0x1
    slt $at, $a1, $a3
    bne $at, $zero, 2f
     lui $v0, %hi(cameras+0x20)
    lw $v0, %lo(cameras+0x20)($v0)
    lw $t9, 0x8($a0)
    nop
    subu $v1, $v0, $t9
    slt $at, $v1, $a2
    beq $at, $zero, 2f
     slt $at, $v1, $a3
    bne $at, $zero, 2f
     nop
    jr $ra
     li $v0, 0x1
2:
    lb $t0, %lo(views+0xB0)($t0)
    lui $a3, 0xFA00                      # 0xFA000001
    ori $a3, $a3, 0x1
    beq $t0, $zero, 3f
     lui $a2, 0x600                       # 0x06000000
    lui $t1, %hi(cameras+0xC8)
    lw $t1, %lo(cameras+0xC8)($t1)
    lw $t2, 0x0($a0)
    lui $t3, %hi(cameras+0xD0)
    lw $t3, %lo(cameras+0xD0)($t3)
    lw $t4, 0x8($a0)
    subu $v0, $t1, $t2
    slt $at, $v0, $a2
    beq $at, $zero, 3f
     subu $v1, $t3, $t4
    slt $at, $v0, $a3
    bne $at, $zero, 3f
     slt $at, $v1, $a2
    beq $at, $zero, 3f
     slt $at, $v1, $a3
    bne $at, $zero, 3f
     nop
    jr $ra
     li $v0, 0x1
3:
    lui $t5, %hi(views+0x160)
    lb $t5, %lo(views+0x160)($t5)
    lui $t6, %hi(cameras+0x178)
    beq $t5, $zero, 4f
     lui $t8, %hi(cameras+0x180)
    lw $t6, %lo(cameras+0x178)($t6)
    lw $t7, 0x0($a0)
    lw $t8, %lo(cameras+0x180)($t8)
    lw $t9, 0x8($a0)
    subu $v0, $t6, $t7
    slt $at, $v0, $a2
    beq $at, $zero, 4f
     subu $v1, $t8, $t9
    slt $at, $v0, $a3
    bne $at, $zero, 4f
     slt $at, $v1, $a2
    beq $at, $zero, 4f
     slt $at, $v1, $a3
    bne $at, $zero, 4f
     nop
    jr $ra
     li $v0, 0x1
4:
    lui $t0, %hi(views+0x210)
    lb $t0, %lo(views+0x210)($t0)
    lui $t1, %hi(cameras+0x228)
    beq $t0, $zero, 5f
     lui $t3, %hi(cameras+0x230)
    lw $t1, %lo(cameras+0x228)($t1)
    lw $t2, 0x0($a0)
    lw $t3, %lo(cameras+0x230)($t3)
    lw $t4, 0x8($a0)
    subu $v0, $t1, $t2
    slt $at, $v0, $a2
    beq $at, $zero, 5f
     subu $v1, $t3, $t4
    slt $at, $v0, $a3
    bne $at, $zero, 5f
     slt $at, $v1, $a2
    beq $at, $zero, 5f
     slt $at, $v1, $a3
    bne $at, $zero, 6f
     move $v0, $zero
    jr $ra
     li $v0, 0x1
5:
    move $v0, $zero
6:
    jr $ra
     nop

# @routine 80049000 ViewDrawsPoint
# WHAT IT DOES: Tells whether a point is near enough to the view being drawn to
#   be drawn in it.
# HOW: Compares x and z with the eye, a square of 0xBA00000 each way. The view
#   keeps the eye with its signs turned.
# Entry: the point. Exit: 1 near, 0 not.
.section .text.ViewDrawsPoint, "ax", @progbits
.globl ViewDrawsPoint
ViewDrawsPoint:
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    lui $t8, %hi(cameras)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 4
    addiu $t8, $t8, %lo(cameras)
    addu $v1, $t7, $t8
    lw $t9, 0x44($v1)
    lw $t1, 0x0($a0)
    lw $t2, 0x4C($v1)
    subu $t0, $zero, $t9
    lw $t4, 0x8($a0)
    lui $a2, 0xBA0                       # 0x0BA00000
    subu $v0, $t0, $t1
    slt $at, $v0, $a2
    subu $t3, $zero, $t2
    beq $at, $zero, 1f
     subu $a1, $t3, $t4
    lui $v1, 0xF460                      # 0xF4600001
    ori $v1, $v1, 0x1
    slt $at, $v0, $v1
    bne $at, $zero, 1f
     slt $at, $a1, $a2
    beq $at, $zero, 1f
     slt $at, $a1, $v1
    bne $at, $zero, 2f
     move $v0, $zero
    jr $ra
     li $v0, 0x1
1:
    move $v0, $zero
2:
    jr $ra
     nop
