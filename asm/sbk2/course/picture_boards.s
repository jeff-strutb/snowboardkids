# The flat pictures that stand along a course: trees, signs, onlookers. Some
# move, some are in a rider's way.

.set noreorder
.set noat
.set nomacro

# @routine 800459A4 PictureBoardsLoad
# WHAT IT DOES: Starts the loading of a set of picture boards.
# HOW: The pictures belong to the course; the list is packed in the cartridge and stands in a table.
# Entry: the task, its course and set filled in. Exit: nothing.
.section .text.PictureBoardsLoad, "ax", @progbits
.globl PictureBoardsLoad
PictureBoardsLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadSecondFile
     lh $a0, 0x14($s0)
    lh $v1, 0x16($s0)
    sw $v0, 0xC($s0)
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $a0, %hi(picture_board_files)
    addu $a0, $a0, $v0
    lw $a0, %lo(picture_board_files)($a0)
    lui $a1, %hi(picture_board_files+0x4)
    addu $a1, $a1, $v0
    lw $a1, %lo(picture_board_files+0x4)($a1)
    lui $a2, %hi(picture_board_files+0x8)
    addu $a2, $a2, $v0
    jal LoadPacked
     lw $a2, %lo(picture_board_files+0x8)($a2)
    lui $a0, %hi(PictureBoardsFree)
    addiu $a0, $a0, %lo(PictureBoardsFree)
    sw $v0, 0x10($s0)
    jal TaskSetEnd
     sw $zero, 0x0($s0)
    lui $a0, %hi(PictureBoardsSetOut)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PictureBoardsSetOut)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80045A28 PictureBoardsSetOut
# WHAT IT DOES: Sets out the picture boards once their list is loaded.
# HOW: Counts it and makes a matrix for each place.
# Entry: the task. Exit: nothing.
.section .text.PictureBoardsSetOut, "ax", @progbits
.globl PictureBoardsSetOut
PictureBoardsSetOut:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    lw $v0, 0x10($s0)
    lw $a0, 0x0($v0)
    lw $v1, 0x10($s0)
    addu $v0, $v0, $a0
    sw $v0, 0x4($s0)
    lw $v0, 0x4($v1)
    addu $v1, $v1, $v0
    sw $v1, 0x8($s0)
    lw $v1, 0x8($s0)
    sh $zero, 0x18($s0)
    lh $v0, 0x0($v1)
    bltz $v0, 2f
     nop
    addu $a0, $v1, $zero
1:
    lhu $v0, 0x18($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x18($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 16
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    lh $v0, 0x0($v1)
    bgez $v0, 1b
     nop
2:
    lh $a0, 0x18($s0)
    jal TaskGetBlock
     sll $a0, $a0, 6
    lh $v1, 0x18($s0)
    addu $s1, $zero, $zero
    blez $v1, 4f
     sw $v0, 0x0($s0)
    lui $s3, %hi(ground_pull_x)
    addiu $s3, $s3, %lo(ground_pull_x)
    addu $s2, $zero, $zero
3:
    lw $a1, 0x8($s0)
    addu $a0, $s3, $zero
    li $a2, 0xC
    addu $a1, $s2, $a1
    jal memcpy
     addiu $a1, $a1, 0x8
    lw $v0, 0x0($s0)
    addiu $a0, $s3, -0x14
    sll $a1, $s1, 6
    jal MatrixFromXform
     addu $a1, $v0, $a1
    lh $v0, 0x18($s0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 3b
     addiu $s2, $s2, 0x14
4:
    lui $a0, %hi(PictureBoardsRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PictureBoardsRun)
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80045B3C PictureBoardsRun
# WHAT IT DOES: Keeps the riders out of the picture boards and has them drawn.
# HOW: The list has those that push first; the first one with no bulk ends that part.
# Entry: the task. Exit: nothing.
.section .text.PictureBoardsRun, "ax", @progbits
.globl PictureBoardsRun
PictureBoardsRun:
    addiu $sp, $sp, -0x38
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    lui $v0, 0x7FFF                      # 0x7FFFFFFF
    ori $v0, $v0, 0xFFFF
    sw $ra, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    lw $v1, 0x1C($s1)
    addu $s0, $zero, $zero
    lh $a0, 0x18($s1)
    addiu $v1, $v1, 0x1
    and $v1, $v1, $v0
    blez $a0, 6f
     sw $v1, 0x1C($s1)
    li $s5, 0x1
    li $s4, 0x2
    li $s3, 0x3
    addu $s2, $zero, $zero
1:
    lw $v0, 0x8($s1)
    addu $a0, $s2, $v0
    lhu $v0, 0x6($a0)
    beql $v0, $zero, 6f
     addu $s0, $zero, $zero
    bne $v0, $s5, 2f
     addiu $a0, $a0, 0x8
    lui $a1, 0x10                        # 0x00100000
    jal TouchHitByPost
     lui $a2, 0xC0                        # 0x00C00000
2:
    lw $v0, 0x8($s1)
    addu $a0, $s2, $v0
    lhu $v0, 0x6($a0)
    bne $v0, $s4, 3f
     addiu $a0, $a0, 0x8
    lui $a1, 0x10                        # 0x00100000
    jal TouchHitByPost
     lui $a2, 0x68                        # 0x00680000
3:
    lw $v0, 0x8($s1)
    addu $a0, $s2, $v0
    lhu $v0, 0x6($a0)
    bne $v0, $s3, 4f
     addiu $a0, $a0, 0x8
    lui $a1, 0x14                        # 0x00140000
    jal TouchHitByPost
     lui $a2, 0x30                        # 0x00300000
4:
    lw $v0, 0x8($s1)
    addu $a0, $s2, $v0
    lhu $v1, 0x6($a0)
    li $v0, 0x4
    bne $v1, $v0, 5f
     addiu $a0, $a0, 0x8
    lui $a1, 0x12                        # 0x00120000
    jal TouchHitByPost
     lui $a2, 0xC0                        # 0x00C00000
5:
    lh $v0, 0x18($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     addiu $s2, $s2, 0x14
    addu $s0, $zero, $zero
6:
    andi $a0, $s0, 0xFFFF
7:
    li $a1, 0x4
    lui $a2, %hi(PictureBoardsDraw)
    addiu $a2, $a2, %lo(PictureBoardsDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 7b
     andi $a0, $s0, 0xFFFF
    lw $ra, 0x30($sp)
    lw $s5, 0x2C($sp)
    lw $s4, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 80045C84 PictureBoardsFree
# WHAT IT DOES: Gives back the memory of the picture boards.
# HOW: Frees the matrices, the pictures and the list.
# Entry: the task. Exit: nothing.
.section .text.PictureBoardsFree, "ax", @progbits
.globl PictureBoardsFree
PictureBoardsFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x0($s0)
    lw $a0, 0xC($s0)
    jal BlockFree
     sw $v0, 0x0($s0)
    lw $a0, 0x10($s0)
    jal BlockFree
     sw $v0, 0xC($s0)
    sw $v0, 0x10($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80045CC8 PictureBoardsDraw
# WHAT IT DOES: Draws the picture boards one view can see.
# HOW: A moving one goes to its next picture every 8 frames. Picture and shape are taken over from the board
#   before when the picture is the same, so a different shape would be missed there.
# Entry: the task. Exit: nothing.
.section .text.PictureBoardsDraw, "ax", @progbits
.globl PictureBoardsDraw
PictureBoardsDraw:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    addiu $sp, $sp, -0x50
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $s7, 0x44($sp)
    li $s7, -0x1
    lui $v0, 0xDE00                      # 0xDE000000
    sw $s3, 0x34($sp)
    sw $ra, 0x48($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    sw $v0, 0x0($v1)
    lui $v0, %hi(picture_setup)
    addiu $v0, $v0, %lo(picture_setup)
    sw $v0, 0x4($v1)
    lh $a0, 0x18($s0)
    li $v0, -0x1
    addiu $v1, $v1, 0x8
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    blez $a0, 20f
     addu $s3, $zero, $zero
    lui $s6, 0xE600                      # 0xE6000000
    lui $s5, 0x700                       # 0x07000000
    lui $s4, 0xE700                      # 0xE7000000
    addu $s1, $zero, $zero
1:
    lw $a0, 0x8($s0)
    addu $a0, $a0, $s1
    jal PlaceTooFar
     addiu $a0, $a0, 0x8
    bne $v0, $zero, 19f
     nop
    lw $v0, 0x8($s0)
    addu $v0, $s1, $v0
    lhu $v1, 0x2($v0)
    beq $v1, $zero, 3f
     lh $a1, 0x0($v0)
    lw $v0, 0x1C($s0)
    srl $v0, $v0, 3
    divu $zero, $v0, $v1
    bne $v1, $zero, 2f
     nop
    break 7
2:
    mfhi $v1
    addu $a1, $a1, $v1
    nop
3:
    beq $a1, $s7, 18f
     andi $v0, $a1, 0x100
    beq $v0, $zero, 10f
     addu $s7, $a1, $zero
    lw $a0, 0xC($s0)
    andi $a1, $a1, 0xFF
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, 0x708                       # 0x07080200
    lui $v0, 0xFD50                      # 0xFD500000
    ori $a0, $a0, 0x200
    sw $v0, 0x0($v1)
    lw $a1, 0x10($sp)
    li $a2, 0x800
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($v1)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    sw $a0, 0xC($v1)
    sw $s6, 0x10($v1)
    sw $zero, 0x14($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x4($v1)
    lhu $a1, 0x18($sp)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v1, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    srl $a0, $a1, 3
    beq $a0, $zero, 4f
     addu $a3, $v0, $zero
    addiu $a2, $a0, 0x7FF
4:
    lhu $v0, 0x1A($sp)
    mult $a1, $v0
    mflo $v0
    addiu $v0, $v0, 0x1
    sra $v0, $v0, 1
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 5f
     li $v1, 0x7FF
5:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    beq $a0, $zero, 8f
     or $a1, $v0, $s5
    div $zero, $a2, $a0
    bne $a0, $zero, 6f
     nop
    break 7
6:
    li $at, -0x1
    bne $a0, $at, 7f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 7f
     nop
    break 6
7:
    mflo $v0
    nop
    nop
    j 9f
     andi $v0, $v0, 0xFFF
8:
    andi $v0, $a2, 0xFFF
9:
    or $v0, $a1, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v0, 0x4($a3)
    sw $s4, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v0, 0x18($sp)
    lui $a3, 0xF500                      # 0xF5000100
    ori $a3, $a3, 0x100
    sw $v1, 0xC($a1)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF548                      # 0xF5480000
    addiu $v0, $v0, 0x7
    sra $v0, $v0, 3
    andi $v0, $v0, 0x1FF
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lhu $v1, 0x18($sp)
    lhu $a0, 0x1A($sp)
    j 17f
     lui $a2, 0x73F                       # 0x073F0000
10:
    lw $a0, 0xC($s0)
    andi $a1, $a1, 0xFFFF
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    lui $a0, 0x708                       # 0x07080200
    lui $v0, 0xFD50                      # 0xFD500000
    ori $a0, $a0, 0x200
    sw $v0, 0x0($v1)
    lw $a1, 0x10($sp)
    li $a2, 0x800
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($v1)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v0, 0x18($v1)
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    sw $a0, 0xC($v1)
    sw $s6, 0x10($v1)
    sw $zero, 0x14($v1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x4($v1)
    lhu $a1, 0x18($sp)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v1, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    srl $a0, $a1, 4
    beq $a0, $zero, 11f
     addu $a3, $v0, $zero
    addiu $a2, $a0, 0x7FF
11:
    lhu $v0, 0x1A($sp)
    mult $a1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 12f
     li $v1, 0x7FF
12:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    beq $a0, $zero, 15f
     or $a1, $v0, $s5
    div $zero, $a2, $a0
    bne $a0, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $a0, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 14f
     nop
    break 6
14:
    mflo $v0
    nop
    nop
    j 16f
     andi $v0, $v0, 0xFFF
15:
    andi $v0, $a2, 0xFFF
16:
    or $v0, $a1, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $v1, 0x8                         # 0x00080200
    ori $v1, $v1, 0x200
    sw $v0, 0x4($a3)
    sw $s4, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v0, 0x18($sp)
    lui $a3, 0xF500                      # 0xF5000100
    ori $a3, $a3, 0x100
    sw $v1, 0xC($a1)
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF540                      # 0xF5400000
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    sra $v0, $v0, 3
    andi $v0, $v0, 0x1FF
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lhu $v1, 0x18($sp)
    lhu $a0, 0x1A($sp)
    lui $a2, 0x703                       # 0x07030000
17:
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x18($a1)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x14($a1)
    lw $v1, 0x14($sp)
    ori $a2, $a2, 0xC000
    addiu $v0, $a1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x28
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x38
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x40
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $zero, 0x24($a1)
    sw $a3, 0x28($a1)
    sw $s5, 0x2C($a1)
    sw $s6, 0x30($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $a2, 0x3C($a1)
    sw $s4, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
    lw $v0, 0x8($s0)
    addu $v0, $s1, $v0
    lhu $v0, 0x4($v0)
    sll $s2, $v0, 2
18:
    lui $v0, 0xDA38                      # 0xDA380003
    ori $v0, $v0, 0x3
    lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $v0, 0x0($v1)
    lw $a0, 0x0($s0)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040000
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    sw $v0, 0xC($v1)
    sll $v0, $s3, 6
    addu $a0, $a0, $v0
    sw $a0, 0x4($v1)
    lw $a0, 0x4($s0)
    ori $a3, $a3, 0x200
    addiu $v0, $v1, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $v1, 0x20
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sll $v0, $s2, 4
    sw $t0, 0x18($v1)
    sw $a3, 0x1C($v1)
    addu $a0, $a0, $v0
    sw $a0, 0x14($v1)
19:
    lh $v0, 0x18($s0)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 1b
     addiu $s1, $s1, 0x14
20:
    lw $ra, 0x48($sp)
    lw $s7, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 80046244 PictureBoardsMake
# WHAT IT DOES: Puts a set of picture boards on the course.
# HOW: Makes their task.
# Entry: the course, whose pictures they use, and the set. Exit: nothing.
.section .text.PictureBoardsMake, "ax", @progbits
.globl PictureBoardsMake
PictureBoardsMake:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    lui $a0, %hi(PictureBoardsLoad)
    addiu $a0, $a0, %lo(PictureBoardsLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x18($sp)
    jal TaskStart
     li $a3, 0xD3
    beq $v0, $zero, 1f
     nop
    sh $s0, 0x14($v0)
    sh $s1, 0x16($v0)
1:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
