# The still boards of a course: flat pictures that stand at fixed places
# (signs and the like), drawn as two triangles each.

.set noreorder
.set noat
.set nomacro

# @routine 800556B0 StillBoardsDraw
# WHAT IT DOES: Draws the still boards of the course that can be seen.
# HOW: Walks the course's table. A board outside the view is skipped. The
#   picture and its palette are loaded only when they differ from the last
#   board's, then the board's own matrix, the view's and four corners.
# Entry: the object. Exit: nothing.
.section .text.StillBoardsDraw, "ax", @progbits
.globl StillBoardsDraw
StillBoardsDraw:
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
    sw $t6, 0x0($s0)
    lui $t8, %hi(flat_drawing_begin)
    addiu $t8, $t8, %lo(flat_drawing_begin)
    lui $t7, 0x600                       # 0x06000000
    lui $a1, %hi(course)
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lh $a1, %lo(course)($a1)
    lui $s1, %hi(still_boards)
    sll $t9, $a1, 2
    addu $s1, $s1, $t9
    lw $s1, %lo(still_boards)($s1)
    lui $s7, %hi(still_board_corners)
    lb $t5, 0x0($s1)
    addu $s7, $s7, $t9
    lw $s7, %lo(still_board_corners)($s7)
    li $at, -0x1
    move $fp, $a0
    li $s2, -0x1
    beq $t5, $at, 12f
     move $s3, $zero
    lui $s6, 0xE700                      # 0xE7000000
    lui $s5, 0x700                       # 0x07000000
    lui $s4, 0xE600                      # 0xE6000000
1:
    jal ViewDrawsPoint
     addiu $a0, $s1, 0x4
    beq $v0, $zero, 11f
     nop
    lb $v0, 0x0($s1)
    lui $a0, %hi(loaded_blocks+0x3A)
    beq $s2, $v0, 10f
     nop
    sll $s2, $v0, 16
    sra $t6, $s2, 16
    lh $a0, %lo(loaded_blocks+0x3A)($a0)
    jal MemoryAddress
     move $s2, $t6
    addiu $t7, $sp, 0xBA
    addiu $t8, $sp, 0xB8
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $v0
    andi $a1, $s2, 0xFFFF
    addiu $a2, $sp, 0xC0
    jal SpriteFindSized
     addiu $a3, $sp, 0xBC
    lw $v1, 0x0($s0)
    lui $t5, 0xFD50                      # 0xFD500000
    addiu $t9, $v1, 0x8
    sw $t9, 0x0($s0)
    sw $t5, 0x0($v1)
    lw $t6, 0xC0($sp)
    lui $t9, 0x708                       # 0x07080200
    sw $t6, 0x4($v1)
    lw $a0, 0x0($s0)
    ori $t9, $t9, 0x200
    addiu $t7, $a0, 0x8
    sw $t7, 0x0($s0)
    lui $t8, 0xF550                      # 0xF5500000
    sw $t8, 0x0($a0)
    sw $t9, 0x4($a0)
    lw $a1, 0x0($s0)
    lui $t7, 0xF300                      # 0xF3000000
    addiu $t5, $a1, 0x8
    sw $t5, 0x0($s0)
    sw $zero, 0x4($a1)
    sw $s4, 0x0($a1)
    lw $t4, 0x0($s0)
    li $t2, 0x7FF
    addiu $t6, $t4, 0x8
    sw $t6, 0x0($s0)
    sw $t7, 0x0($t4)
    lh $t8, 0xBA($sp)
    lh $t9, 0xB8($sp)
    lh $v0, 0xBA($sp)
    multu $t8, $t9
    mflo $a2
    addiu $a2, $a2, 0x3
    sra $t5, $a2, 2
    addiu $a2, $t5, -0x1
    slti $at, $a2, 0x7FF
    beq $at, $zero, 2f
     nop
    b 2f
     move $t2, $a2
2:
    bgez $v0, 3f
     sra $t6, $v0, 4
    addiu $at, $v0, 0xF
    sra $t6, $at, 4
3:
    bgtz $t6, 4f
     move $v0, $t6
    b 5f
     li $t3, 0x1
4:
    move $t3, $v0
5:
    bgtz $v0, 6f
     addiu $t7, $t3, 0x7FF
    b 7f
     li $t1, 0x1
6:
    move $t1, $v0
7:
    div $zero, $t7, $t1
    bne $t1, $zero, 8f
     nop
    break 7
8:
    li $at, -0x1
    bne $t1, $at, 9f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 9f
     nop
    break 6
9:
    andi $t6, $t2, 0xFFF
    sll $t7, $t6, 12
    lui $at, 0xF540                      # 0xF5400000
    mflo $t8
    andi $t9, $t8, 0xFFF
    or $t5, $t9, $s5
    or $t8, $t5, $t7
    sw $t8, 0x4($t4)
    lw $v0, 0x0($s0)
    nop
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    lh $t5, 0xBA($sp)
    lw $v0, 0x0($s0)
    sra $t7, $t5, 1
    addiu $t8, $t7, 0x7
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sra $t9, $t8, 3
    andi $t6, $t9, 0x1FF
    sll $t5, $t6, 9
    lui $t8, 0x8                         # 0x00080200
    ori $t8, $t8, 0x200
    or $t7, $t5, $at
    sw $t7, 0x0($v0)
    sw $t8, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t6, 0xF200                      # 0xF2000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    sw $t6, 0x0($v0)
    lh $t5, 0xBA($sp)
    nop
    addiu $t7, $t5, -0x1
    lh $t5, 0xB8($sp)
    sll $t8, $t7, 2
    andi $t9, $t8, 0xFFF
    addiu $t7, $t5, -0x1
    sll $t8, $t7, 2
    sll $t6, $t9, 12
    andi $t9, $t8, 0xFFF
    or $t5, $t6, $t9
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t8, 0xFD10                      # 0xFD100000
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $t8, 0x0($v0)
    lw $t6, 0xBC($sp)
    move $a2, $v0
    sw $t6, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t5, 0xE800                      # 0xE8000000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $t5, 0x0($v0)
    move $a3, $v0
    lw $v0, 0x0($s0)
    lui $t8, 0xF500                      # 0xF5000100
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    ori $t8, $t8, 0x100
    sw $t8, 0x0($v0)
    sw $s5, 0x4($v0)
    move $t0, $v0
    lw $v0, 0x0($s0)
    lui $t7, 0x703                       # 0x0703C000
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s4, 0x0($v0)
    move $v1, $v0
    lw $v0, 0x0($s0)
    ori $t7, $t7, 0xC000
    addiu $t9, $v0, 0x8
    sw $t9, 0x0($s0)
    lui $t5, 0xF000                      # 0xF0000000
    sw $t5, 0x0($v0)
    sw $t7, 0x4($v0)
    move $a0, $v0
    lw $v0, 0x0($s0)
    nop
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    sw $zero, 0x4($v0)
    sw $s6, 0x0($v0)
    move $a1, $v0
10:
    lw $v0, 0x0($s0)
    lui $t9, 0x102                       # 0x01020040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    ori $t9, $t9, 0x40
    sw $t9, 0x0($v0)
    lw $t5, 0x18($fp)
    sll $t7, $s3, 6
    addu $t8, $t5, $t7
    sw $t8, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t9, 0x100                       # 0x01000040
    addiu $t6, $v0, 0x8
    sw $t6, 0x0($s0)
    ori $t9, $t9, 0x40
    lui $t5, %hi(billboard_mtx)
    sw $t9, 0x0($v0)
    lw $t5, %lo(billboard_mtx)($t5)
    lui $t8, 0x400                       # 0x0400103F
    sw $t5, 0x4($v0)
    lw $v0, 0x0($s0)
    ori $t8, $t8, 0x103F
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    sw $t8, 0x0($v0)
    lb $t9, 0x0($s1)
    lui $t6, 0xB106                      # 0xB1060000
    sll $t5, $t9, 6
    addu $t7, $t5, $s7
    sw $t7, 0x4($v0)
    lw $v0, 0x0($s0)
    lui $t9, 0x6                         # 0x00060200
    addiu $t8, $v0, 0x8
    sw $t8, 0x0($s0)
    ori $t9, $t9, 0x200
    ori $t6, $t6, 0x402
    sw $t6, 0x0($v0)
    sw $t9, 0x4($v0)
11:
    lb $t5, 0x10($s1)
    li $at, -0x1
    addiu $s1, $s1, 0x10
    bne $t5, $at, 1b
     addiu $s3, $s3, 0x1
12:
    lw $v0, 0x0($s0)
    lui $t6, %hi(flat_drawing_end)
    addiu $t7, $v0, 0x8
    sw $t7, 0x0($s0)
    addiu $t6, $t6, %lo(flat_drawing_end)
    lui $t8, 0x600                       # 0x06000000
    sw $t8, 0x0($v0)
    sw $t6, 0x4($v0)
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

# @routine 80055B04 StillBoardsUpdate
# WHAT IT DOES: Has the still boards drawn, every frame.
# HOW: Puts StillBoardsDraw on the draw list scene_draw_list_5.
# Entry: the object. Exit: nothing.
.section .text.StillBoardsUpdate, "ax", @progbits
.globl StillBoardsUpdate
StillBoardsUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(scene_draw_list_5)
    lui $a1, %hi(StillBoardsDraw)
    addiu $a1, $a1, %lo(StillBoardsDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(scene_draw_list_5)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80055B34 StillBoardsInit
# WHAT IT DOES: Sets up the still boards of a course.
# HOW: Counts the course's table up to its -1, takes memory for a matrix each
#   and keeps its handle in loaded_blocks, then makes every matrix the identity
#   moved to the board's place. A course without any still gets the object.
# Entry: the object. Exit: nothing.
.section .text.StillBoardsInit, "ax", @progbits
.globl StillBoardsInit
StillBoardsInit:
    addiu $sp, $sp, -0x48
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v1, %hi(still_boards)
    sll $t7, $t6, 2
    addu $v1, $v1, $t7
    lw $v1, %lo(still_boards)($v1)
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
    sh $v0, 0x4E($v1)
    lh $a0, 0x4E($v1)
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
    lui $a1, %hi(StillBoardsUpdate)
    addiu $a1, $a1, %lo(StillBoardsUpdate)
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
