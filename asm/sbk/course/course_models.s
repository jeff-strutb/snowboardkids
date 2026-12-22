# The models that belong to a course and that nobody runs into: one object
# holds the course's whole list.

.set noreorder
.set noat
.set nomacro

# @routine 8006AF48 CourseModelsDraw
# WHAT IT DOES: Draws the models of the course that can be seen.
# HOW: Walks the list up to model -1 and skips what is outside the view. The
#   segments of the things' files are set only before the first model drawn.
# Entry: the object. Exit: nothing.
.section .text.CourseModelsDraw, "ax", @progbits
.globl CourseModelsDraw
CourseModelsDraw:
    addiu $sp, $sp, -0x40
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    sw $s4, 0x28($sp)
    lui $s4, %hi(course_model_lists)
    sll $t7, $t6, 2
    addu $s4, $s4, $t7
    lw $s4, %lo(course_model_lists)($s4)
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    sw $a0, 0x40($sp)
    lh $t8, 0x0($s4)
    li $at, -0x1
    li $s7, 0x1
    beq $t8, $at, 4f
     move $s5, $zero
    lui $s6, %hi(loaded_blocks)
    lui $s1, %hi(gfx_next)
    addiu $s1, $s1, %lo(gfx_next)
    addiu $s6, $s6, %lo(loaded_blocks)
    lui $fp, 0xE700                      # 0xE7000000
1:
    jal ViewDrawsPoint
     addiu $a0, $s4, 0x4
    beq $v0, $zero, 3f
     nop
    beq $s7, $zero, 2f
     nop
    lw $s0, 0x0($s1)
    lui $t1, 0xBC00                      # 0xBC000806
    addiu $t9, $s0, 0x8
    sw $t9, 0x0($s1)
    sw $zero, 0x4($s0)
    sw $fp, 0x0($s0)
    lw $s2, 0x0($s1)
    ori $t1, $t1, 0x806
    addiu $t0, $s2, 0x8
    sw $t0, 0x0($s1)
    sw $t1, 0x0($s2)
    lh $a0, 0x14($s6)
    jal MemoryAddress
     move $s7, $zero
    sw $v0, 0x4($s2)
    lw $s3, 0x0($s1)
    lui $t3, 0xBC00                      # 0xBC000C06
    addiu $t2, $s3, 0x8
    sw $t2, 0x0($s1)
    ori $t3, $t3, 0xC06
    sw $t3, 0x0($s3)
    lh $a0, 0x16($s6)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s3)
2:
    lw $s0, 0x0($s1)
    lui $t5, 0x102                       # 0x01020040
    addiu $t4, $s0, 0x8
    sw $t4, 0x0($s1)
    ori $t5, $t5, 0x40
    sw $t5, 0x0($s0)
    lw $t6, 0x40($sp)
    sll $t8, $s5, 6
    lw $t7, 0x18($t6)
    lui $t1, 0x600                       # 0x06000000
    addu $t9, $t7, $t8
    sw $t9, 0x4($s0)
    lw $s0, 0x0($s1)
    lui $t4, %hi(thing_models)
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s1)
    sw $t1, 0x0($s0)
    lh $t2, 0x0($s4)
    nop
    sll $t3, $t2, 2
    addu $t4, $t4, $t3
    lw $t4, %lo(thing_models)($t4)
    nop
    sw $t4, 0x4($s0)
3:
    lh $t5, 0x14($s4)
    li $at, -0x1
    addiu $s4, $s4, 0x14
    bne $t5, $at, 1b
     addiu $s5, $s5, 0x1
4:
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8006B0D8 CourseModelsUpdate
# WHAT IT DOES: Has the models drawn.
# HOW: Puts the drawing in the list of the solid models.
# Entry: the object. Exit: nothing.
.section .text.CourseModelsUpdate, "ax", @progbits
.globl CourseModelsUpdate
CourseModelsUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(scene_draw_list_2)
    lui $a1, %hi(CourseModelsDraw)
    addiu $a1, $a1, %lo(CourseModelsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8006B108 CourseModelsInit
# WHAT IT DOES: Sets up the models of the course.
# HOW: Counts the list, takes memory for one matrix each and works them out
#   once, for the models never move.
# Entry: the object. Exit: nothing.
.section .text.CourseModelsInit, "ax", @progbits
.globl CourseModelsInit
CourseModelsInit:
    addiu $sp, $sp, -0x68
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v1, %hi(course_model_lists)
    sll $t7, $t6, 2
    addu $v1, $v1, $t7
    lw $v1, %lo(course_model_lists)($v1)
    sw $ra, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lh $t8, 0x0($v1)
    li $v0, -0x1
    move $s4, $a0
    move $s3, $zero
    beq $v0, $t8, 2f
     move $s0, $v1
1:
    lh $t9, 0x14($s0)
    addiu $s3, $s3, 0x1
    bne $v0, $t9, 1b
     addiu $s0, $s0, 0x14
2:
    beq $s3, $zero, 5f
     move $s0, $v1
    sll $a0, $s3, 6
    jal MemoryTake
     sw $a0, 0x30($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x44($v1)
    lh $a0, 0x44($v1)
    jal MemoryAddress
     nop
    sw $v0, 0x18($s4)
    blez $s3, 4f
     move $s1, $zero
    addiu $s2, $sp, 0x38
3:
    lh $a1, 0x10($s0)
    jal TurnY
     move $a0, $s2
    lw $t0, 0x4($s0)
    sll $t4, $s1, 6
    sw $t0, 0x4C($sp)
    lw $t1, 0x8($s0)
    move $a0, $s2
    sw $t1, 0x50($sp)
    lw $t2, 0xC($s0)
    nop
    sw $t2, 0x54($sp)
    lw $t3, 0x18($s4)
    jal MatrixFromXform
     addu $a1, $t3, $t4
    addiu $s1, $s1, 0x1
    bne $s1, $s3, 3b
     addiu $s0, $s0, 0x14
4:
    lw $a0, 0x18($s4)
    lw $a1, 0x30($sp)
    jal osWritebackDCache
     nop
5:
    lui $a1, %hi(CourseModelsUpdate)
    addiu $a1, $a1, %lo(CourseModelsUpdate)
    jal ObjectSetUpdate
     move $a0, $s4
    lw $ra, 0x2C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x68
