# The blinking boards of a course: flat pictures at fixed places that change
# between two pictures every four frames.

.set noreorder
.set noat
.set nomacro

# @routine 80056CA0 BlinkingBoardsDraw
# WHAT IT DOES: Draws the blinking boards of the course that can be seen.
# HOW: As the still boards, but the picture is the kind's first or the next one
#   by bit 2 of the frame count, and all share one set of corners.
# Entry: the object. Exit: nothing.
.section .text.BlinkingBoardsDraw, "ax", @progbits
.globl BlinkingBoardsDraw
BlinkingBoardsDraw:
    addiu $sp, $sp, -0xD0
    sw $s0, 0x20($sp)
    lui $s0, %hi(gfx_next)
    addiu $s0, $s0, %lo(gfx_next)
    lw $v0, 0x0($s0)
    sw $ra, 0x44($sp)
    addiu $t6, $v0, 0x8
    sw $fp, 0x40($sp)
    sw $s7, 0x3C($sp)
    sw $s6, 0x38($sp)
    sw $s5, 0x34($sp)
    sw $s4, 0x30($sp)
    sw $s3, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $a0, 0xD0($sp)
    sw $t6, 0x0($s0)
    lui $t8, %hi(flat_drawing_begin)
    addiu $t8, $t8, %lo(flat_drawing_begin)
    lui $t7, 0x600                       # 0x06000000
    lui $t9, %hi(course)
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lh $t9, %lo(course)($t9)
    lui $s2, %hi(blinking_boards)
    sll $t5, $t9, 2
    addu $s2, $s2, $t5
    lw $s2, %lo(blinking_boards)($s2)
    li $at, -0x1
    lb $t6, 0x0($s2)
    li $s5, -0x1
    beq $t6, $at, 13f
     move $s3, $zero
    lui $fp, 0xE700                      # 0xE7000000
    lui $s7, 0x700                       # 0x07000000
    lui $s6, 0xE600                      # 0xE6000000
1:
    jal ViewDrawsPoint
     addiu $a0, $s2, 0x4
    beq $v0, $zero, 12f
     lui $t9, %hi(blinking_board_pictures)
    lb $t7, 0x0($s2)
    lui $t5, %hi(frame_counter)
    lh $t5, %lo(frame_counter)($t5)
    sll $t8, $t7, 1
    addu $t9, $t9, $t8
    andi $t6, $t5, 0x4
    lhu $t9, %lo(blinking_board_pictures)($t9)
    bgez $t6, 2f
     sra $t7, $t6, 2
    addiu $at, $t6, 0x3
    sra $t7, $at, 2
2:
    addu $s1, $t9, $t7
    sll $t8, $s1, 16
    sra $t5, $t8, 16
    lui $s4, %hi(blinking_board_corners)
    move $s1, $t5
    beq $t5, $s5, 11f
     addiu $s4, $s4, %lo(blinking_board_corners)
    sll $s5, $t5, 16
    lui $a0, %hi(loaded_blocks+0x38)
    sra $t6, $s5, 16
    lh $a0, %lo(loaded_blocks+0x38)($a0)
    jal MemoryAddress
     move $s5, $t6
    addiu $t9, $sp, 0xBA
    addiu $t7, $sp, 0xB8
    sw $t7, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a0, $v0
    andi $a1, $s1, 0xFFFF
    addiu $a2, $sp, 0xC0
    jal SpriteFindSized
     addiu $a3, $sp, 0xBC
    lw $v1, 0x0($s0)
    lui $t5, 0xFD50                      # 0xFD500000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s0)
    sw $t5, 0x0($v1)
    lw $t6, 0xC0($sp)
    lui $t8, 0x708                       # 0x07080200
    sw $t6, 0x4($v1)
    lw $a0, 0x0($s0)
    ori $t8, $t8, 0x200
    addiu $t9, $a0, 0x8
    sw $t9, 0x0($s0)
    lui $t7, 0xF550                      # 0xF5500000
    sw $t7, 0x0($a0)
    sw $t8, 0x4($a0)
    lw $a1, 0x0($s0)
    lui $t9, 0xF300                      # 0xF3000000
    addiu $t5, $a1, 0x8
    sw $t5, 0x0($s0)
    sw $zero, 0x4($a1)
    sw $s6, 0x0($a1)
    lw $t4, 0x0($s0)
    li $t2, 0x7FF
    addiu $t6, $t4, 0x8
    sw $t6, 0x0($s0)
    sw $t9, 0x0($t4)
    lh $t7, 0xBA($sp)
    lh $t8, 0xB8($sp)
    lh $v0, 0xBA($sp)
    multu $t7, $t8
    mflo $a2
    addiu $a2, $a2, 0x3
    sra $t5, $a2, 2
    addiu $a2, $t5, -0x1
    slti $at, $a2, 0x7FF
    beq $at, $zero, 3f
     nop
    b 3f
     move $t2, $a2
3:
    bgez $v0, 4f
     sra $t6, $v0, 4
    addiu $at, $v0, 0xF
    sra $t6, $at, 4
4:
    bgtz $t6, 5f
     move $v0, $t6
    b 6f
     li $t3, 0x1
5:
    move $t3, $v0
6:
    bgtz $v0, 7f
     addiu $t9, $t3, 0x7FF
    b 8f
     li $t1, 0x1
7:
    move $t1, $v0
8:
    div $zero, $t9, $t1
    bne $t1, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $t1, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $t9, $at, 10f
     nop
    break 6
10:
    andi $t6, $t2, 0xFFF
    sll $t9, $t6, 12
    lui $at, 0xF540                      # 0xF5400000
    mflo $t7
    andi $t8, $t7, 0xFFF
    or $t5, $t8, $s7
    or $t7, $t5, $t9
    sw $t7, 0x4($t4)
    lw $v0, 0x0($s0)
    nop
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $fp, 0x0($v0)
    lh $t5, 0xBA($sp)
    lw $v0, 0x0($s0)
    sra $t9, $t5, 1
    addiu $t7, $t9, 0x7
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sra $t8, $t7, 3
    andi $t6, $t8, 0x1FF
    sll $t5, $t6, 9
    lui $t7, 0x8                         # 0x00080200
    ori $t7, $t7, 0x200
    or $t9, $t5, $at
    sw $t9, 0x0($v0)
    sw $t7, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0xF200                      # 0xF2000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sw $t6, 0x0($v0)
    lh $t5, 0xBA($sp)
    nop
    addiu $t9, $t5, -0x1
    lh $t5, 0xB8($sp)
    sll $t7, $t9, 2
    andi $t8, $t7, 0xFFF
    addiu $t9, $t5, -0x1
    sll $t7, $t9, 2
    sll $t6, $t8, 12
    andi $t8, $t7, 0xFFF
    or $t5, $t6, $t8
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t7, 0xFD10                      # 0xFD100000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    sw $t7, 0x0($v0)
    lw $t6, 0xBC($sp)
    move $a2, $v0
    sw $t6, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0xE800                      # 0xE8000000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    move $a3, $v0
    lw $v0, 0x0($s0)
    lui $t7, 0xF500                      # 0xF5000100
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    ori $t7, $t7, 0x100
    sw $t7, 0x0($v0)
    sw $s7, 0x4($v0)
    move $t0, $v0
    lw $v0, 0x0($s0)
    lui $t9, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    move $v1, $v0
    lw $v0, 0x0($s0)
    ori $t9, $t9, 0xC000
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    lui $t5, 0xF000                      # 0xF0000000
    sw $t5, 0x0($v0)
    sw $t9, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($s0)
    nop
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $fp, 0x0($v0)
    move $a1, $v0
11:
    lw $v0, 0x0($s0)
    lui $t8, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    ori $t8, $t8, 0x40
    sw $t8, 0x0($v0)
    lw $t5, 0xD0($sp)
    sll $t7, $s3, 6
    lw $t9, 0x18($t5)
    lui $t5, 0x100                       # 0x01000040
    addu $t6, $t9, $t7
    sw $t6, 0x4($v0)
    lw $v0, 0x0($s0)
    ori $t5, $t5, 0x40
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    lui $t9, %hi(billboard_mtx)
    sw $t5, 0x0($v0)
    lw $t9, %lo(billboard_mtx)($t9)
    lui $t6, 0x400                       # 0x0400103F
    sw $t9, 0x4($v0)
    lw $v0, 0x0($s0)
    ori $t6, $t6, 0x103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $s4, 0x4($v0)
    sw $t6, 0x0($v0)
    lw $v0, 0x0($s0)
    lui $t9, 0x6                         # 0x00060200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    lui $t5, 0xB106                      # 0xB1060402
    ori $t5, $t5, 0x402
    ori $t9, $t9, 0x200
    sw $t9, 0x4($v0)
    sw $t5, 0x0($v0)
12:
    lb $t7, 0x10($s2)
    li $at, -0x1
    addiu $s2, $s2, 0x10
    bne $t7, $at, 1b
     addiu $s3, $s3, 0x1
13:
    lw $v0, 0x0($s0)
    lui $t5, %hi(flat_drawing_end)
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    addiu $t5, $t5, %lo(flat_drawing_end)
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v0)
    sw $t5, 0x4($v0)
    lw $ra, 0x44($sp)
    lw $fp, 0x40($sp)
    lw $s7, 0x3C($sp)
    lw $s6, 0x38($sp)
    lw $s5, 0x34($sp)
    lw $s4, 0x30($sp)
    lw $s3, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0xD0

# @routine 8005711C BlinkingBoardsUpdate
# WHAT IT DOES: Has the blinking boards drawn, every frame.
# HOW: Puts BlinkingBoardsDraw on the draw list scene_draw_list_5.
# Entry: the object. Exit: nothing.
.section .text.BlinkingBoardsUpdate, "ax", @progbits
.globl BlinkingBoardsUpdate
BlinkingBoardsUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(BlinkingBoardsDraw)
    addiu $a1, $a1, %lo(BlinkingBoardsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_5)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8005714C BlinkingBoardsInit
# WHAT IT DOES: Sets up the blinking boards of a course.
# HOW: Counts the course's table up to its -1, takes memory for a matrix each
#   and keeps its handle in loaded_blocks, then makes every matrix the identity
#   moved to the board's place. A course without any still gets the object.
# Entry: the object. Exit: nothing.
.section .text.BlinkingBoardsInit, "ax", @progbits
.globl BlinkingBoardsInit
BlinkingBoardsInit:
    addiu $sp, $sp, -0x48
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v1, %hi(blinking_boards)
    sll $t7, $t6, 2
    addu $v1, $v1, $t7
    lw $v1, %lo(blinking_boards)($v1)
    sw $ra, 0x2C($sp)
    sw $s5, 0x28($sp)
    sw $s4, 0x24($sp)
    sw $s3, 0x20($sp)
    sw $s2, 0x1C($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lb $t8, 0x0($v1)
    li $v0, -0x1
    move $s5, $a0
    move $s3, $zero
    beq $v0, $t8, 2f
     move $s0, $v1
1:
    lb $t9, 0x10($s0)
    addiu $s3, $s3, 0x1
    bne $v0, $t9, 1b
     addiu $s0, $s0, 0x10
2:
    beq $s3, $zero, 6f
     move $s0, $v1
    sll $a0, $s3, 6
    jal MemoryTake
     sw $a0, 0x30($sp)
    lui $v1, %hi(loaded_blocks)
    addiu $v1, $v1, %lo(loaded_blocks)
    sh $v0, 0x50($v1)
    lh $a0, 0x50($v1)
    jal MemoryAddress
     nop
    sw $v0, 0x18($s5)
    blez $s3, 5f
     move $s1, $zero
    lui $s4, %hi(mtx_identity)
    addiu $s4, $s4, %lo(mtx_identity)
    move $s2, $zero
3:
    lw $t0, 0x18($s5)
    move $t4, $s4
    addiu $t3, $s4, 0x3C
    addu $t1, $t0, $s2
4:
    lw $at, 0x0($t4)
    addiu $t4, $t4, 0xC
    sw $at, 0x0($t1)
    lw $at, -0x8($t4)
    addiu $t1, $t1, 0xC
    sw $at, -0x8($t1)
    lw $at, -0x4($t4)
    bne $t4, $t3, 4b
     sw $at, -0x4($t1)
    lw $at, 0x0($t4)
    sll $t6, $s1, 6
    sw $at, 0x0($t1)
    lw $t5, 0x18($s5)
    addiu $a1, $s0, 0x4
    jal MatrixSetPlace
     addu $a0, $t5, $t6
    addiu $s1, $s1, 0x1
    addiu $s2, $s2, 0x40
    bne $s1, $s3, 3b
     addiu $s0, $s0, 0x10
5:
    lw $a0, 0x18($s5)
    lw $a1, 0x30($sp)
    jal osWritebackDCache
     nop
6:
    lui $a1, %hi(BlinkingBoardsUpdate)
    addiu $a1, $a1, %lo(BlinkingBoardsUpdate)
    jal ObjectSetUpdate
     move $a0, $s5
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48
