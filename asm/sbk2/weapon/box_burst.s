# The burst an item box makes when a rider touches it: eight shapes, one a frame.

.set noreorder
.set noat
.set nomacro

# @routine 800492C0 BoxBurstLoad
# WHAT IT DOES: Loads the burst's pictures.
# HOW: They come from the file of the weapons' pictures.
# Entry: the task. Exit: nothing.
.section .text.BoxBurstLoad, "ax", @progbits
.globl BoxBurstLoad
BoxBurstLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal EffectPicturesLoad
     addu $s0, $a0, $zero
    lui $a0, %hi(BoxBurstFree)
    addiu $a0, $a0, %lo(BoxBurstFree)
    jal TaskSetEnd
     sw $v0, 0x0($s0)
    lui $a0, %hi(BoxBurstBegin)
    jal TaskRunStep
     addiu $a0, $a0, %lo(BoxBurstBegin)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80049300 BoxBurstBegin
# WHAT IT DOES: Finds the burst's picture.
# HOW: Number 0x33 for a box of shots, 0x34 for one of items.
# Entry: the task. Exit: nothing.
.section .text.BoxBurstBegin, "ax", @progbits
.globl BoxBurstBegin
BoxBurstBegin:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $v0, 0x3C($s0)
    bne $v0, $zero, 1f
     li $a1, 0x34
    li $a1, 0x33
1:
    lw $a0, 0x0($s0)
    jal SheetFindPicture
     addiu $a2, $s0, 0x4
    lui $a0, %hi(BoxBurstRun)
    addiu $a0, $a0, %lo(BoxBurstRun)
    jal TaskRunStep
     sw $zero, 0x38($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004934C BoxBurstRun
# WHAT IT DOES: Shows the burst's eight steps.
# HOW: Each step has corners of its own.
# Entry: the task. Exit: nothing.
.section .text.BoxBurstRun, "ax", @progbits
.globl BoxBurstRun
BoxBurstRun:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $ra, 0x1C($sp)
    sw $s2, 0x18($sp)
    jal SceneMemory
     sw $s0, 0x10($sp)
    lw $a0, 0x38($s1)
    addu $s2, $v0, $zero
    li $v0, 0x8
    bne $a0, $v0, 1f
     addu $s0, $zero, $zero
    jal TaskEnd
     nop
    j 3f
     nop
1:
    lw $v1, 0x44($s2)
    sll $v0, $a0, 1
    addu $v0, $v0, $a0
    sll $v0, $v0, 7
    addiu $v0, $v0, 0x2C0
    sw $zero, 0x30($s1)
    addu $v1, $v1, $v0
    sw $v1, 0x34($s1)
    andi $a0, $s0, 0xFFFF
2:
    li $a1, 0x1
    lui $a2, %hi(BoxBurstDraw)
    addiu $a2, $a2, %lo(BoxBurstDraw)
    jal DrawAdd
     addu $a3, $s1, $zero
    addiu $s0, $s0, 0x1
    slti $v0, $s0, 0x4
    bne $v0, $zero, 2b
     andi $a0, $s0, 0xFFFF
    lbu $v0, 0x76($s2)
    bne $v0, $zero, 3f
     nop
    lw $v0, 0x38($s1)
    addiu $v0, $v0, 0x1
    sw $v0, 0x38($s1)
3:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80049404 BoxBurstFree
# WHAT IT DOES: Gives back the burst's pictures.
# HOW: Frees the file.
# Entry: the task. Exit: nothing.
.section .text.BoxBurstFree, "ax", @progbits
.globl BoxBurstFree
BoxBurstFree:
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

# @routine 80049430 BoxBurstDraw
# WHAT IT DOES: Draws the burst in one view.
# HOW: Loads its picture; the matrix is made by the first view and used by the others. Without room for one nothing is drawn.
# Entry: the task. Exit: nothing.
.section .text.BoxBurstDraw, "ax", @progbits
.globl BoxBurstDraw
BoxBurstDraw:
    addiu $sp, $sp, -0x30
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    lui $a0, 0xE300                      # 0xE3001001
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    ori $a0, $a0, 0x1001
    lui $v1, 0xE700                      # 0xE7000000
    lui $t0, 0x700                       # 0x07000000
    sw $ra, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $v1, 0x0($v0)
    ori $v1, $zero, 0x8000
    sw $v1, 0xC($v0)
    lui $v1, 0xFD50                      # 0xFD500000
    sw $zero, 0x4($v0)
    sw $a0, 0x8($v0)
    sw $v1, 0x10($v0)
    lw $a0, 0x4($s0)
    li $a2, 0x800
    lui $v1, 0xF550                      # 0xF5500000
    sw $v1, 0x18($v0)
    lui $v1, 0xE600                      # 0xE6000000
    sw $v1, 0x20($v0)
    lui $v1, 0xF300                      # 0xF3000000
    sw $v1, 0x28($v0)
    li $v1, -0x1
    lui $at, %hi(drawn_last)
    sh $v1, %lo(drawn_last)($at)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x20
    sw $t0, 0x1C($v0)
    sw $zero, 0x24($v0)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    sw $a0, 0x14($v0)
    lhu $a1, 0xC($s0)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v0, $v0, 0x30
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    srl $a0, $a1, 4
    beq $a0, $zero, 1f
     addu $a3, $v1, $zero
    addiu $a2, $a0, 0x7FF
1:
    lhu $v0, 0xE($s0)
    mult $a1, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 2f
     li $v1, 0x7FF
2:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    beq $a0, $zero, 5f
     or $a1, $v0, $t0
    div $zero, $a2, $a0
    bne $a0, $zero, 3f
     nop
    break 7
3:
    li $at, -0x1
    bne $a0, $at, 4f
     lui $at, 0x8000                      # 0x80000000
    bne $a2, $at, 4f
     nop
    break 6
4:
    mflo $v0
    nop
    nop
    j 6f
     andi $v0, $v0, 0xFFF
5:
    andi $v0, $a2, 0xFFF
6:
    or $v0, $a1, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $s1, 0xE700                      # 0xE7000000
    sw $v0, 0x4($a3)
    lui $a3, 0xF500                      # 0xF5000100
    sw $s1, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v0, 0xC($s0)
    ori $a3, $a3, 0x100
    lui $v1, 0xF200                      # 0xF2000000
    sw $v1, 0x10($a1)
    lui $v1, 0xF540                      # 0xF5400000
    sw $zero, 0xC($a1)
    srl $v0, $v0, 1
    addiu $v0, $v0, 0x7
    sra $v0, $v0, 3
    andi $v0, $v0, 0x1FF
    sll $v0, $v0, 9
    or $v0, $v0, $v1
    sw $v0, 0x8($a1)
    lhu $v0, 0xC($s0)
    lhu $v1, 0xE($s0)
    lui $a2, 0x703                       # 0x07030000
    lui $a0, 0xFD10                      # 0xFD100000
    sw $a0, 0x18($a1)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x14($a1)
    lw $v1, 0x8($s0)
    ori $a2, $a2, 0xC000
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x20($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x2C($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x30($a1)
    lui $v0, 0xF000                      # 0xF0000000
    sw $zero, 0x24($a1)
    sw $a3, 0x28($a1)
    sw $zero, 0x34($a1)
    sw $v0, 0x38($a1)
    sw $a2, 0x3C($a1)
    sw $s1, 0x40($a1)
    sw $zero, 0x44($a1)
    sw $v1, 0x1C($a1)
    lw $v1, 0x30($s0)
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
    addiu $a1, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $a1, %lo(draw_list_end)($at)
    bne $v1, $zero, 7f
     lui $v1, 0xE300                      # 0xE3000000
    jal PictureAlloc
     li $a0, 0x40
    beq $v0, $zero, 8f
     sw $v0, 0x30($s0)
    addiu $a0, $s0, 0x10
    jal MatrixFromXformSmall
     addu $a1, $v0, $zero
    lui $v1, 0xE300                      # 0xE3000C00
7:
    ori $v1, $v1, 0xC00
    lui $v0, %hi(draw_list_end)
    lw $v0, %lo(draw_list_end)($v0)
    lui $a0, 0xDB06                      # 0xDB060008
    ori $a0, $a0, 0x8
    sw $v1, 0x8($v0)
    lui $v1, 0x8                         # 0x00080000
    sw $s1, 0x0($v0)
    sw $zero, 0x4($v0)
    sw $v1, 0xC($v0)
    sw $a0, 0x10($v0)
    lw $a0, 0x34($s0)
    lui $v1, 0xDA38                      # 0xDA380003
    ori $v1, $v1, 0x3
    sw $v1, 0x18($v0)
    sw $a0, 0x14($v0)
    lw $a0, 0x30($s0)
    addiu $v1, $v0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    addiu $v1, $v0, 0x28
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $v1, 0xDE00                      # 0xDE000000
    sw $v1, 0x20($v0)
    lui $v1, %hi(box_burst_list)
    addiu $v1, $v1, %lo(box_burst_list)
    sw $v1, 0x24($v0)
    sw $a0, 0x1C($v0)
8:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 80049794 BoxBurstMake
# WHAT IT DOES: Makes a burst where a box stands.
# HOW: Makes its task with the box's turn and place.
# Entry: the box's turn and place, its kind. Exit: nothing.
.section .text.BoxBurstMake, "ax", @progbits
.globl BoxBurstMake
BoxBurstMake:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a1, $zero
    lui $a0, %hi(BoxBurstLoad)
    addiu $a0, $a0, %lo(BoxBurstLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    li $a3, 0xEB
    sw $ra, 0x1C($sp)
    jal TaskStart
     sw $s0, 0x10($sp)
    addu $s0, $v0, $zero
    beq $s0, $zero, 1f
     addiu $a0, $s0, 0x10
    addu $a1, $s1, $zero
    jal memcpy
     li $a2, 0x20
    sw $s2, 0x3C($s0)
1:
    lw $ra, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
