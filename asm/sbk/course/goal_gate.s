# The gates over the course, at the start and at the goal.

.set noreorder
.set noat
.set nomacro

# @routine 800640D8 GoalGateDraw
# WHAT IT DOES: Draws a gate, when near the view.
# HOW: Shows the last lap's model in the view of a rider who is on it.
# Entry: the gate. Exit: nothing.
.section .text.GoalGateDraw, "ax", @progbits
.globl GoalGateDraw
GoalGateDraw:
    lui $t6, %hi(first_view_of_frame)
    lbu $t6, %lo(first_view_of_frame)($t6)
    addiu $sp, $sp, -0x38
    sw $s0, 0x18($sp)
    move $s0, $a0
    beq $t6, $zero, 1f
     sw $ra, 0x1C($sp)
    li $t7, 0x1
    sb $t7, 0x50($a0)
1:
    jal ViewDrawsPoint
     addiu $a0, $s0, 0x18
    beq $v0, $zero, 5f
     lw $ra, 0x1C($sp)
    lbu $t8, 0x50($s0)
    addiu $a0, $s0, 0x24
    beq $t8, $zero, 2f
     nop
    jal MatrixMake
     sb $zero, 0x50($s0)
    sw $v0, 0x44($s0)
2:
    lw $t9, 0x44($s0)
    lui $t1, %hi(lap_count)
    beq $t9, $zero, 4f
     lui $t2, %hi(view_number)
    lbu $t2, %lo(view_number)($t2)
    lui $t4, %hi(riders+0x508)
    sll $t3, $t2, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 5
    addu $t3, $t3, $t2
    sll $t3, $t3, 2
    subu $t3, $t3, $t2
    sll $t3, $t3, 2
    addu $t4, $t4, $t3
    lb $t4, %lo(riders+0x508)($t4)
    lh $t1, %lo(lap_count)($t1)
    addiu $t5, $t4, 0x1
    slt $at, $t5, $t1
    bne $at, $zero, 3f
     move $a3, $zero
    li $a3, 0x1
3:
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    lw $v1, 0x0($a1)
    lui $t7, 0xE700                      # 0xE7000000
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    sw $t7, 0x0($v1)
    sw $zero, 0x4($v1)
    lw $v1, 0x0($a1)
    lui $t9, 0xBC00                      # 0xBC000806
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($a1)
    ori $t9, $t9, 0x806
    lui $a0, %hi(loaded_blocks+0x10)
    sw $t9, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x10)($a0)
    sw $a3, 0x30($sp)
    jal MemoryAddress
     sw $v1, 0x28($sp)
    lw $a2, 0x28($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($a2)
    lw $v1, 0x0($a1)
    lui $t3, 0xBC00                      # 0xBC000C06
    addiu $t2, $v1, 0x8
    sw $t2, 0x0($a1)
    ori $t3, $t3, 0xC06
    lui $a0, %hi(loaded_blocks+0x12)
    sw $t3, 0x0($v1)
    lh $a0, %lo(loaded_blocks+0x12)($a0)
    jal MemoryAddress
     sw $v1, 0x24($sp)
    lw $t0, 0x24($sp)
    lw $a3, 0x30($sp)
    lui $a1, %hi(gfx_next)
    addiu $a1, $a1, %lo(gfx_next)
    sw $v0, 0x4($t0)
    lw $v1, 0x0($a1)
    lui $t1, 0x102                       # 0x01020040
    addiu $t4, $v1, 0x8
    sw $t4, 0x0($a1)
    ori $t1, $t1, 0x40
    sw $t1, 0x0($v1)
    lw $t5, 0x44($s0)
    lui $t7, 0x600                       # 0x06000000
    sw $t5, 0x4($v1)
    lw $v1, 0x0($a1)
    sll $t8, $a3, 2
    addiu $t6, $v1, 0x8
    sw $t6, 0x0($a1)
    addu $t9, $s0, $t8
    sw $t7, 0x0($v1)
    lw $t2, 0x48($t9)
    nop
    sw $t2, 0x4($v1)
4:
    lw $ra, 0x1C($sp)
5:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8006426C GoalGateUpdate
# WHAT IT DOES: Has the gate drawn.
# HOW: Puts it on the draw list each frame.
# Entry: the gate. Exit: nothing.
.section .text.GoalGateUpdate, "ax", @progbits
.globl GoalGateUpdate
GoalGateUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(scene_draw_list_4)
    lui $a1, %hi(GoalGateDraw)
    addiu $a1, $a1, %lo(GoalGateDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_4)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006429C GoalGateInit
# WHAT IT DOES: Puts a gate in its place.
# HOW: Place and facing from the ground: piece 1 for the first gate, the
#   course's own for the second. Its models from the course's row.
# Entry: the gate. Exit: nothing.
.section .text.GoalGateInit, "ax", @progbits
.globl GoalGateInit
GoalGateInit:
    addiu $sp, $sp, -0x38
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lhu $v0, 0x10($a0)
    move $s0, $a0
    beq $v0, $zero, 1f
     li $a0, 0x1
    li $at, 0x1
    beq $v0, $at, 2f
     lui $t7, %hi(course)
    b 3f
     lh $a1, 0x32($sp)
1:
    addiu $t6, $sp, 0x32
    sw $t6, 0x10($sp)
    addiu $a1, $s0, 0x18
    addiu $a2, $s0, 0x1C
    jal SegmentCornerGet
     addiu $a3, $s0, 0x20
    b 3f
     lh $a1, 0x32($sp)
2:
    lh $t7, %lo(course)($t7)
    lui $a0, %hi(course_info)
    sll $t8, $t7, 3
    addu $t8, $t8, $t7
    sll $t8, $t8, 3
    addu $a0, $a0, $t8
    lh $a0, %lo(course_info)($a0)
    addiu $t9, $sp, 0x32
    sw $t9, 0x10($sp)
    addiu $a1, $s0, 0x18
    addiu $a2, $s0, 0x1C
    jal SegmentCornerGet
     addiu $a3, $s0, 0x20
    lh $a1, 0x32($sp)
3:
    jal TurnY
     addiu $a0, $s0, 0x24
    lw $t0, 0x18($s0)
    lw $t1, 0x1C($s0)
    lw $t2, 0x20($s0)
    lhu $v0, 0x10($s0)
    lui $a2, %hi(course)
    addiu $a2, $a2, %lo(course)
    sw $t0, 0x38($s0)
    sw $t1, 0x3C($s0)
    sw $t2, 0x40($s0)
    lh $t7, 0x0($a2)
    lui $v1, %hi(goal_gate_models)
    sll $t3, $v0, 1
    addiu $v1, $v1, %lo(goal_gate_models)
    sll $t4, $t3, 2
    addu $t5, $v1, $t4
    sll $t8, $t7, 4
    addu $t9, $t5, $t8
    lw $t0, 0x0($t9)
    sll $t1, $t3, 2
    sw $t0, 0x48($s0)
    lh $t4, 0x0($a2)
    addu $t2, $v1, $t1
    sll $t6, $t4, 4
    addu $t7, $t2, $t6
    lw $t5, 0x4($t7)
    lui $a1, %hi(GoalGateUpdate)
    addiu $a1, $a1, %lo(GoalGateUpdate)
    move $a0, $s0
    jal ObjectSetUpdate
     sw $t5, 0x4C($s0)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x38
