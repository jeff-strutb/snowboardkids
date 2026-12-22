# A small moving picture with a place of its own on seven of the courses. On
# the first course it leaps away when a rider comes near.

.set noreorder
.set noat
.set nomacro

# @routine 80046298 LeapingSpriteLoad
# WHAT IT DOES: Loads the pictures of the leaping sprite.
# HOW: They come from the common picture file.
# Entry: the task. Exit: nothing.
.section .text.LeapingSpriteLoad, "ax", @progbits
.globl LeapingSpriteLoad
LeapingSpriteLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal CourseThingsLoadLargeFile
     addu $s0, $a0, $zero
    lui $a0, %hi(LeapingSpriteFree)
    addiu $a0, $a0, %lo(LeapingSpriteFree)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(LeapingSpritePlace)
    jal TaskSetStep
     addiu $a0, $a0, %lo(LeapingSpritePlace)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 800462D8 LeapingSpritePlace
# WHAT IT DOES: Puts the sprite in its place on this course.
# HOW: The place comes from the table of course spots. Courses without one never get past this routine.
# Entry: the task. Exit: nothing.
# @table 8009E7C0 LeapingSpritePlace_table
.section .text.LeapingSpritePlace, "ax", @progbits
.globl LeapingSpritePlace
LeapingSpritePlace:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    addiu $a0, $s1, 0x4
    lw $a1, 0x0($s1)
    addu $a2, $zero, $zero
    jal WorldPictureSetFrame
     addu $s0, $v0, $zero
    lw $v0, 0x44($s0)
    addiu $v0, $v0, 0x40
    sw $v0, 0x4($s1)
    lbu $v1, 0x5C($s0)
    sltiu $v0, $v1, 0xA
    beq $v0, $zero, 10f
     sll $v0, $v1, 2
    lui $at, %hi(LeapingSpritePlace_table)
    addu $at, $at, $v0
    lw $v0, %lo(LeapingSpritePlace_table)($at)
    jr $v0
     nop
1:
    lw $a1, 0x48($s0)
    addiu $a0, $s1, 0x8
    li $a2, 0xC
    jal memcpy
     addiu $a1, $a1, 0x24
    lui $a0, %hi(LeapingSpriteWait)
    j 9f
     addiu $a0, $a0, %lo(LeapingSpriteWait)
2:
    lw $a1, 0x48($s0)
    addiu $a0, $s1, 0x8
    li $a2, 0xC
    j 8f
     addiu $a1, $a1, 0x1C8
3:
    lw $a1, 0x48($s0)
    addiu $a0, $s1, 0x8
    li $a2, 0xC
    j 8f
     addiu $a1, $a1, 0x1EC
4:
    lw $a1, 0x48($s0)
    addiu $a0, $s1, 0x8
    li $a2, 0xC
    j 8f
     addiu $a1, $a1, 0x1F8
5:
    lw $a1, 0x48($s0)
    addiu $a0, $s1, 0x8
    li $a2, 0xC
    j 8f
     addiu $a1, $a1, 0x204
6:
    lw $a1, 0x48($s0)
    addiu $a0, $s1, 0x8
    li $a2, 0xC
    j 8f
     addiu $a1, $a1, 0x234
7:
    lw $a1, 0x48($s0)
    addiu $a0, $s1, 0x8
    li $a2, 0xC
    addiu $a1, $a1, 0x240
8:
    jal memcpy
     nop
    lui $a0, %hi(LeapingSpriteDraw)
    addiu $a0, $a0, %lo(LeapingSpriteDraw)
9:
    jal TaskSetStep
     nop
10:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
.section .rodata.LeapingSpritePlace_table, "a", @progbits
LeapingSpritePlace_table:
    .word 1b
    .word 3b
    .word 4b
    .word 10b
    .word 10b
    .word 5b
    .word 2b
    .word 10b
    .word 6b
    .word 7b

# @routine 800463F4 LeapingSpriteDraw
# WHAT IT DOES: Moves the sprite in its place and draws it.
# HOW: Two pictures take turns, about 8 frames each. The picture is set again in every frame but the first of the
#   eight, so each comes one frame late.
# Entry: the task. Exit: nothing.
.section .text.LeapingSpriteDraw, "ax", @progbits
.globl LeapingSpriteDraw
LeapingSpriteDraw:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s0, 0x10($sp)
    lhu $v0, 0x24($s1)
    addiu $v0, $v0, 0x1
    andi $a2, $v0, 0xF
    andi $v0, $v0, 0x7
    beq $v0, $zero, 1f
     sh $a2, 0x24($s1)
    lw $a1, 0x0($s1)
    addiu $a0, $s1, 0x4
    jal WorldPictureSetFrame
     srl $a2, $a2, 3
1:
    addu $s0, $zero, $zero
    addu $a0, $s0, $zero
2:
    jal WorldPictureShow
     addiu $a1, $s1, 0x4
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     addu $a0, $s0, $zero
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80046464 LeapingSpriteWait
# WHAT IT DOES: Waits for a rider to come near on the first course.
# HOW: Near means a rider on one of the pieces of ground 6 to 10.
# Entry: the task. Exit: nothing.
.section .text.LeapingSpriteWait, "ax", @progbits
.globl LeapingSpriteWait
LeapingSpriteWait:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    jal SceneMemory
     sw $s0, 0x18($sp)
    addu $a0, $s1, $zero
    jal LeapingSpriteDraw
     addu $s0, $v0, $zero
    lbu $v0, 0x5F($s0)
    blez $v0, 3f
     addu $v1, $zero, $zero
    lui $a1, 0xC                         # 0x000C0000
    addu $a0, $zero, $zero
1:
    lw $v0, 0x10($s0)
    addu $v0, $a0, $v0
    lhu $v0, 0xB94($v0)
    addiu $v0, $v0, -0x6
    sltiu $v0, $v0, 0x5
    beq $v0, $zero, 2f
     addiu $v1, $v1, 0x1
    lui $a0, %hi(LeapingSpriteLeap)
    addiu $a0, $a0, %lo(LeapingSpriteLeap)
    jal TaskSetStep
     sw $a1, 0x28($s1)
    j 3f
     nop
2:
    lbu $v0, 0x5F($s0)
    slt $v0, $v1, $v0
    bne $v0, $zero, 1b
     addiu $a0, $a0, 0xBE8
3:
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800464F4 LeapingSpriteLeap
# WHAT IT DOES: The sprite leaps away.
# HOW: Moves at an even speed and falls back in a curve; it is gone below a fixed height.
# Entry: the task. Exit: nothing.
.section .text.LeapingSpriteLeap, "ax", @progbits
.globl LeapingSpriteLeap
LeapingSpriteLeap:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a3, 0x2                         # 0x00027D76
    ori $a3, $a3, 0x7D76
    lui $t0, 0x4                         # 0x00044DDE
    ori $t0, $t0, 0x4DDE
    lui $t1, 0xFFFE                      # 0xFFFE8000
    ori $t1, $t1, 0x8000
    lui $a2, 0x2C15                      # 0x2C150614
    sw $ra, 0x14($sp)
    lw $v0, 0x8($s0)
    lw $v1, 0x10($s0)
    lw $a0, 0x28($s0)
    lw $a1, 0xC($s0)
    ori $a2, $a2, 0x614
    addu $v0, $v0, $a3
    addu $v1, $v1, $t0
    addu $a0, $a0, $t1
    addu $a1, $a1, $a0
    slt $a2, $a2, $a1
    sw $v0, 0x8($s0)
    sw $v1, 0x10($s0)
    sw $a0, 0x28($s0)
    bne $a2, $zero, 1f
     sw $a1, 0xC($s0)
    jal TaskEnd
     nop
1:
    jal LeapingSpriteDraw
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004657C LeapingSpriteFree
# WHAT IT DOES: Gives back the sprite's pictures.
# HOW: Frees the file.
# Entry: the task. Exit: nothing.
.section .text.LeapingSpriteFree, "ax", @progbits
.globl LeapingSpriteFree
LeapingSpriteFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    sw $v0, 0x0($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
