# The boards of the shooting course: flat pictures that turn to the view, change
# their picture when a shot hits them for the first time and are counted.

.set noreorder
.set noat
.set nomacro

# @routine 890BB2B0 TargetBoardsLoad
# WHAT IT DOES: Loads what the boards need.
# HOW: The sheet of their pictures and the list of their places; the rest is done when both are there.
# Entry: the task. Exit: nothing.
.section .text.TargetBoardsLoad, "ax", @progbits
.globl TargetBoardsLoad
TargetBoardsLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal CourseThingsLoadSecondSmall
     addu $s0, $a0, $zero
    lui $a0, 0x40                        # 0x00400000
    addiu $a0, $a0, 0x60A0
    lui $a1, 0x40                        # 0x00400000
    addiu $a1, $a1, 0x62B0
    li $a2, 0x160
    jal LoadPacked
     sw $v0, 0xC($s0)
    lui $a0, %hi(TargetBoardsEnd)
    addiu $a0, $a0, %lo(TargetBoardsEnd)
    sw $v0, 0x10($s0)
    jal TaskSetEnd
     sw $zero, 0x0($s0)
    lui $a0, %hi(TargetBoardsSetUp)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TargetBoardsSetUp)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 890BB310 TargetBoardsSetUp
# WHAT IT DOES: Sets the boards up.
# HOW: Counts the places, makes a matrix for each and lets the race know the boards.
# Entry: the task. Exit: nothing.
.section .text.TargetBoardsSetUp, "ax", @progbits
.globl TargetBoardsSetUp
TargetBoardsSetUp:
    addiu $sp, $sp, -0x30
    sw $s0, 0x18($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    jal SceneMemory
     sw $s1, 0x1C($sp)
    lw $v1, 0x10($s0)
    lui $a0, %hi(target_board_corners)
    addiu $a0, $a0, %lo(target_board_corners)
    sw $a0, 0x4($s0)
    lw $a0, 0x0($v1)
    addu $v1, $v1, $a0
    sw $v1, 0x8($s0)
    lw $a0, 0x8($s0)
    sh $zero, 0x16($s0)
    lb $v1, 0x0($a0)
    bltz $v1, 2f
     addu $s3, $v0, $zero
    addu $v1, $a0, $zero
1:
    lhu $v0, 0x16($s0)
    addiu $v0, $v0, 0x1
    sh $v0, 0x16($s0)
    sll $v0, $v0, 16
    sra $v0, $v0, 12
    addu $v0, $v0, $v1
    lb $v0, 0x0($v0)
    bgez $v0, 1b
     nop
2:
    lh $a0, 0x16($s0)
    jal TaskGetBlock
     sll $a0, $a0, 6
    lh $v1, 0x16($s0)
    addu $s1, $zero, $zero
    blez $v1, 4f
     sw $v0, 0x0($s0)
    lui $s2, %hi(ground_pull_x)
    addiu $s2, $s2, %lo(ground_pull_x)
3:
    lw $v0, 0x8($s0)
    sll $a1, $s1, 4
    addu $v0, $a1, $v0
    sb $zero, 0x0($v0)
    lw $v0, 0x8($s0)
    addu $a0, $s2, $zero
    li $a2, 0xC
    addu $a1, $a1, $v0
    jal memcpy
     addiu $a1, $a1, 0x4
    lw $v0, 0x0($s0)
    addiu $a0, $s2, -0x14
    sll $a1, $s1, 6
    jal MatrixFromXform
     addu $a1, $v0, $a1
    lh $v0, 0x16($s0)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 3b
     nop
4:
    lui $a0, %hi(TargetBoardsRun)
    addiu $a0, $a0, %lo(TargetBoardsRun)
    jal TaskSetStep
     sw $s0, 0x24($s3)
    lw $ra, 0x28($sp)
    lw $s3, 0x24($sp)
    lw $s2, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 890BB428 TargetBoardsRun
# WHAT IT DOES: Lets the boards block the riders and draws them in the four views.
# HOW: Each is a post of radius 0x180000 and height 0x300000.
# Entry: the task. Exit: nothing.
.section .text.TargetBoardsRun, "ax", @progbits
.globl TargetBoardsRun
TargetBoardsRun:
    addiu $sp, $sp, -0x28
    sw $s1, 0x1C($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x20($sp)
    sw $s0, 0x18($sp)
    lh $v0, 0x16($s1)
    blez $v0, 2f
     addu $s0, $zero, $zero
    lui $a1, 0x18                        # 0x00180000
1:
    lw $a0, 0x8($s1)
    lui $a2, 0x30                        # 0x00300000
    sll $v0, $s0, 4
    addu $a0, $a0, $v0
    jal TouchHitByPost
     addiu $a0, $a0, 0x4
    lh $v0, 0x16($s1)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 1b
     lui $a1, 0x18                        # 0x00180000
2:
    addu $s0, $zero, $zero
    andi $a0, $s0, 0xFFFF
3:
    li $a1, 0x4
    lui $a2, %hi(TargetBoardsDraw)
    addiu $a2, $a2, %lo(TargetBoardsDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 3b
     andi $a0, $s0, 0xFFFF
    lw $ra, 0x20($sp)
    lw $s1, 0x1C($sp)
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 890BB4B8 TargetBoardsEnd
# WHAT IT DOES: Ends the boards.
# HOW: Takes them from the race and gives their memory back.
# Entry: the task. Exit: nothing.
.section .text.TargetBoardsEnd, "ax", @progbits
.globl TargetBoardsEnd
TargetBoardsEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SceneMemory
     addu $s0, $a0, $zero
    sw $zero, 0x24($v0)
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

# @routine 890BB504 TargetBoardsHitTest
# WHAT IT DOES: Tells whether a shot hits a board, and counts it when it is the first hit.
# HOW: The middle of a board is 0x180000 above its place. A box is tried before the distance.
# Entry: the shot's place, its radius. Exit: 0 for no hit, 1 for a board hit for the first time, 2 for one that was hit before.
.section .text.TargetBoardsHitTest, "ax", @progbits
.globl TargetBoardsHitTest
TargetBoardsHitTest:
    addiu $sp, $sp, -0x50
    sw $s6, 0x40($sp)
    addu $s6, $a0, $zero
    sw $s0, 0x28($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x48($sp)
    sw $s7, 0x44($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    jal SceneMemory
     sw $s1, 0x2C($sp)
    addu $s5, $v0, $zero
    lw $s1, 0x24($s5)
    bne $s1, $zero, 2f
     addu $s3, $zero, $zero
    j 6f
     addu $v0, $zero, $zero
1:
    sb $v0, 0x0($v1)
    lbu $v0, 0x5A($s5)
    lw $a0, 0x10($s5)
    addiu $v0, $v0, 0x1
    jal VoiceWhenFreeFourth
     sb $v0, 0x5A($s5)
    j 6f
     li $v0, 0x1
2:
    lh $v1, 0x16($s1)
    lui $v0, 0x14                        # 0x00140000
    blez $v1, 5f
     addu $s2, $s0, $v0
    lui $s7, 0xFFE8                      # 0xFFE80000
    subu $s4, $zero, $s2
    addiu $a0, $sp, 0x10
3:
    addu $a1, $s6, $zero
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x8($s1)
    sll $s0, $s3, 4
    lw $v1, 0x10($sp)
    addu $v0, $s0, $v0
    lw $v0, 0x4($v0)
    subu $a0, $v1, $v0
    sw $a0, 0x10($sp)
    lw $v0, 0x8($s1)
    lw $v1, 0x14($sp)
    addu $v0, $s0, $v0
    lw $v0, 0x8($v0)
    addu $v1, $v1, $s7
    subu $a1, $v1, $v0
    sw $a1, 0x14($sp)
    lw $v0, 0x8($s1)
    lw $v1, 0x18($sp)
    addu $v0, $s0, $v0
    lw $v0, 0xC($v0)
    subu $a2, $v1, $v0
    slt $v0, $s4, $a0
    beq $v0, $zero, 4f
     sw $a2, 0x18($sp)
    slt $v0, $a0, $s2
    beq $v0, $zero, 4f
     slt $v0, $s4, $a1
    beq $v0, $zero, 4f
     slt $v0, $a1, $s2
    beq $v0, $zero, 4f
     slt $v0, $s4, $a2
    beq $v0, $zero, 4f
     slt $v0, $a2, $s2
    beq $v0, $zero, 4f
     nop
    jal LengthOfLine
     nop
    slt $v0, $v0, $s2
    beq $v0, $zero, 4f
     nop
    lw $v0, 0x8($s1)
    addu $v1, $s0, $v0
    lb $v0, 0x0($v1)
    beq $v0, $zero, 1b
     li $v0, 0x1
    j 6f
     li $v0, 0x2
4:
    lh $v0, 0x16($s1)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 3b
     addiu $a0, $sp, 0x10
5:
    addu $v0, $zero, $zero
6:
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

# @routine 890BB690 TargetBoardsDraw
# WHAT IT DOES: Draws the boards that can be seen.
# HOW: A picture and its palette are loaded only when they differ from the last board's.
# Entry: the task. Exit: nothing.
.section .text.TargetBoardsDraw, "ax", @progbits
.globl TargetBoardsDraw
TargetBoardsDraw:
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    addiu $sp, $sp, -0x48
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    sw $s3, 0x34($sp)
    li $s3, -0x1
    lui $v0, 0xDE00                      # 0xDE000000
    sw $s2, 0x30($sp)
    sw $ra, 0x44($sp)
    sw $s6, 0x40($sp)
    sw $s5, 0x3C($sp)
    sw $s4, 0x38($sp)
    sw $s0, 0x28($sp)
    sw $v0, 0x0($v1)
    lui $v0, %hi(picture_setup)
    addiu $v0, $v0, %lo(picture_setup)
    sw $v0, 0x4($v1)
    lh $a0, 0x16($s1)
    li $v0, -0x1
    addiu $v1, $v1, 0x8
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    blez $a0, 10f
     addu $s2, $zero, $zero
    lui $s6, 0xE600                      # 0xE6000000
    lui $s5, 0x700                       # 0x07000000
    lui $s4, 0xE700                      # 0xE7000000
1:
    lw $a0, 0x8($s1)
    sll $s0, $s2, 4
    addu $a0, $a0, $s0
    jal PlaceTooFar
     addiu $a0, $a0, 0x4
    bne $v0, $zero, 9f
     nop
    lw $v0, 0x8($s1)
    addu $v0, $s0, $v0
    lb $v0, 0x0($v0)
    beql $s3, $v0, 8f
     lui $v0, 0xDA38                      # 0xDA380000
    addu $s3, $v0, $zero
    lw $a0, 0xC($s1)
    andi $a1, $s3, 0xFFFF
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
    beq $a0, $zero, 2f
     addu $a3, $v0, $zero
    addiu $a2, $a0, 0x7FF
2:
    lhu $v0, 0x1A($sp)
    mult $a1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 3f
     li $v1, 0x7FF
3:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    beq $a0, $zero, 6f
     or $a1, $v0, $s5
    div $zero, $a2, $a0
    bne $a0, $zero, 4f
     nop
    break 7
4:
    li $at, -0x1
    bne $a0, $at, 5f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 5f
     nop
    break 6
5:
    mflo $v0
    nop
    nop
    j 7f
     andi $v0, $v0, 0xFFF
6:
    andi $v0, $a2, 0xFFF
7:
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
    lui $v0, 0xDA38                      # 0xDA380003
8:
    ori $v0, $v0, 0x3
    lui $a1, 0xDA38                      # 0xDA380001
    ori $a1, $a1, 0x1
    lui $a2, 0x100                       # 0x01004008
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a2, $a2, 0x4008
    lui $t0, 0x600                       # 0x06000604
    sw $v0, 0x0($v1)
    lw $a0, 0x0($s1)
    lui $v0, %hi(view_turn_matrix)
    lw $v0, %lo(view_turn_matrix)($v0)
    ori $t0, $t0, 0x604
    lui $a3, 0x4                         # 0x00040000
    sw $a1, 0x8($v1)
    sw $a2, 0x10($v1)
    sw $v0, 0xC($v1)
    sll $v0, $s2, 6
    addu $a0, $a0, $v0
    sw $a0, 0x4($v1)
    lw $a0, 0x4($s1)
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
    sw $t0, 0x18($v1)
    sw $a3, 0x1C($v1)
    sw $a0, 0x14($v1)
9:
    lh $v0, 0x16($s1)
    addiu $s2, $s2, 0x1
    slt $v0, $s2, $v0
    bne $v0, $zero, 1b
     nop
10:
    lw $ra, 0x44($sp)
    lw $s6, 0x40($sp)
    lw $s5, 0x3C($sp)
    lw $s4, 0x38($sp)
    lw $s3, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x48

# @routine 890BBA50 TargetBoardsMake
# WHAT IT DOES: Makes the boards of the shooting course.
# HOW: Makes their task and leaves it a number nothing here reads.
# Entry: the number. Exit: nothing.
.section .text.TargetBoardsMake, "ax", @progbits
.globl TargetBoardsMake
TargetBoardsMake:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(TargetBoardsLoad)
    addiu $a0, $a0, %lo(TargetBoardsLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x14($sp)
    jal TaskStart
     li $a3, 0x32
    bnel $v0, $zero, 1f
     sh $s0, 0x14($v0)
1:
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
