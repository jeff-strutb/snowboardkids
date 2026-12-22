# The course's name shown at the start of a race, which then fades.

.set noreorder
.set noat
.set nomacro

# @routine 8005475C CourseSignDraw
# WHAT IT DOES: Draws the sign and the name on it, both in two halves.
# HOW: The colours are those of the images, the alpha is the sign's.
# Entry: the sign. Exit: nothing.
.section .text.CourseSignDraw, "ax", @progbits
.globl CourseSignDraw
CourseSignDraw:
    addiu $sp, $sp, -0x20
    sw $s0, 0x18($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    sw $ra, 0x1C($sp)
    addiu $t6, $v0, 0x8
    sw $a0, 0x20($sp)
    sw $t6, 0x0($s0)
    lui $t7, 0xE700                      # 0xE7000000
    sw $t7, 0x0($v0)
    sw $zero, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t9, 0xFC11                      # 0xFC119623
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    lui $t0, 0xFF2F                      # 0xFF2FFFFF
    ori $t0, $t0, 0xFFFF
    ori $t9, $t9, 0x9623
    sw $t9, 0x0($v0)
    sw $t0, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t2, 0xB900                      # 0xB900031D
    addiu $t1, $v0, 0x8
    sw $t1, 0x0($s0)
    lui $t3, 0x50                        # 0x00504240
    ori $t3, $t3, 0x4240
    ori $t2, $t2, 0x31D
    sw $t2, 0x0($v0)
    sw $t3, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0xFA00                      # 0xFA000000
    addiu $t4, $v0, 0x8
    sw $t4, 0x0($s0)
    sw $t5, 0x0($v0)
    lw $t6, 0x20($sp)
    li $at, -0x100
    lh $t7, 0x1A($t6)
    lui $a0, %hi(loaded_blocks+0x38)
    andi $t8, $t7, 0xFF
    or $t9, $t8, $at
    sw $t9, 0x4($v0)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    li $a0, -0x54
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x5D
    lui $a0, %hi(loaded_blocks+0x38)
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     nop
    li $a0, 0x4
    li $a1, -0x10
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x5E
    lui $a0, %hi(loaded_blocks+0x3A)
    lh $a0, %lo(loaded_blocks+0x3A)($a0)
    jal MemoryAddress
     nop
    lui $t0, %hi(course)
    lh $t0, %lo(course)($t0)
    lui $a3, %hi(course_name_images)
    sll $t1, $t0, 1
    addu $a3, $a3, $t1
    lhu $a3, %lo(course_name_images)($a3)
    li $a0, -0x4C
    li $a1, -0xC
    jal SpriteDraw
     move $a2, $v0
    lui $a0, %hi(loaded_blocks+0x3A)
    lh $a0, %lo(loaded_blocks+0x3A)($a0)
    jal MemoryAddress
     nop
    lui $t2, %hi(course)
    lh $t2, %lo(course)($t2)
    lui $a3, %hi(course_name_images)
    sll $t3, $t2, 1
    addu $a3, $a3, $t3
    lh $a3, %lo(course_name_images)($a3)
    li $a0, 0x4
    addiu $a3, $a3, 0x1
    andi $t4, $a3, 0xFFFF
    move $a3, $t4
    li $a1, -0xC
    jal SpriteDraw
     move $a2, $v0
    lw $v0, 0x0($s0)
    lui $t7, %hi(flat_dl)
    addiu $t5, $v0, 0x8
    sw $t5, 0x0($s0)
    addiu $t7, $t7, %lo(flat_dl)
    lui $t6, 0x600                       # 0x06000000
    sw $t6, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $ra, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 800548F4 CourseSignUpdate
# WHAT IT DOES: Runs the sign: a second or so in full, then it fades.
# HOW: 0x20 less alpha each frame; at none it is freed.
# Entry: the sign. Exit: nothing.
.section .text.CourseSignUpdate, "ax", @progbits
.globl CourseSignUpdate
CourseSignUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lh $v0, 0x18($a0)
    move $a2, $a0
    beq $v0, $zero, 1f
     lui $a1, %hi(CourseSignDraw)
    addiu $t6, $v0, -0x1
    b 2f
     sh $t6, 0x18($a0)
1:
    lh $t7, 0x1A($a2)
    nop
    addiu $t8, $t7, -0x20
    sh $t8, 0x1A($a2)
    lh $t9, 0x1A($a2)
    nop
    bgtz $t9, 2f
     nop
    jal ObjectFree
     move $a0, $a2
    b 3f
     lw $ra, 0x14($sp)
2:
    lui $a0, %hi(front_draw_list)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     addiu $a1, $a1, %lo(CourseSignDraw)
    lw $ra, 0x14($sp)
3:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80054968 CourseSignInit
# WHAT IT DOES: Starts the sign.
# HOW: 62 frames before it fades.
# Entry: the sign. Exit: nothing.
.section .text.CourseSignInit, "ax", @progbits
.globl CourseSignInit
CourseSignInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x3E
    li $t7, 0xFF
    lui $a1, %hi(CourseSignUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(CourseSignUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
