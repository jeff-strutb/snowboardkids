# Parts of a course whose picture moves over them all the time, such as water.

.set noreorder
.set noat
.set nomacro

# @routine 800465A8 ScrollingStripLoad
# WHAT IT DOES: Loads what a scrolling strip needs.
# HOW: The course's model files and its pictures.
# Entry: the task, filled in by its maker. Exit: nothing.
.section .text.ScrollingStripLoad, "ax", @progbits
.globl ScrollingStripLoad
ScrollingStripLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal CourseLoadPlainFile
     lh $a0, 0x48($s0)
    lh $a0, 0x48($s0)
    jal CourseLoadThirdFile
     sw $v0, 0x24($s0)
    addu $a0, $s0, $zero
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sw $v0, 0x28($s0)
    jal memcpy
     sw $zero, 0x2C($s0)
    lh $a0, 0x48($s0)
    jal CourseLoadSecondFile
     nop
    lui $a0, %hi(ScrollingStripFree)
    addiu $a0, $a0, %lo(ScrollingStripFree)
    sw $v0, 0x3C($s0)
    sh $zero, 0x44($s0)
    jal TaskSetEnd
     sh $zero, 0x46($s0)
    lui $a0, %hi(ScrollingStripRun)
    jal TaskSetStep
     addiu $a0, $a0, %lo(ScrollingStripRun)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80046628 ScrollingStripRun
# WHAT IT DOES: Moves the picture on and has the strip drawn in every view.
# HOW: The place goes round at 256; each of the three lists of the model that is there goes to its own drawing list.
# Entry: the task. Exit: nothing.
.section .text.ScrollingStripRun, "ax", @progbits
.globl ScrollingStripRun
ScrollingStripRun:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lhu $v0, 0x44($s0)
    lhu $a0, 0x4A($s0)
    lhu $v1, 0x46($s0)
    lhu $a1, 0x4C($s0)
    addu $v0, $v0, $a0
    sh $v0, 0x44($s0)
    lbu $v0, 0x45($s0)
    addu $v1, $v1, $a1
    sh $v1, 0x46($s0)
    lbu $v1, 0x47($s0)
    addu $s1, $zero, $zero
    sw $zero, 0x30($s0)
    sh $v0, 0x44($s0)
    sh $v1, 0x46($s0)
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(ScrollingStripDrawSolid)
    addiu $a2, $a2, %lo(ScrollingStripDrawSolid)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(ScrollingStripDrawCutOut)
    addiu $a2, $a2, %lo(ScrollingStripDrawCutOut)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beql $v0, $zero, 4f
     addiu $s1, $s1, 0x1
    andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(ScrollingStripDrawClear)
    addiu $a2, $a2, %lo(ScrollingStripDrawClear)
    jal DrawAdd
     addu $a3, $s0, $zero
    addiu $s1, $s1, 0x1
4:
    slti $v0, $s1, 0x4
    bne $v0, $zero, 1b
     nop
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80046708 ScrollingStripFree
# WHAT IT DOES: Gives back what a scrolling strip had loaded.
# HOW: Frees the three files.
# Entry: the task. Exit: nothing.
.section .text.ScrollingStripFree, "ax", @progbits
.globl ScrollingStripFree
ScrollingStripFree:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x24($s0)
    lw $a0, 0x28($s0)
    jal BlockFree
     sw $v0, 0x24($s0)
    lw $a0, 0x3C($s0)
    jal BlockFree
     sw $v0, 0x28($s0)
    sw $v0, 0x3C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8004674C ScrollingStripPicture
# WHAT IT DOES: Loads the strip's picture, moved to where it is now.
# HOW: Finds the powers of two in its width and height so that it repeats, and sets the tile's window a second time
#   with the place added.
# Entry: the task. Exit: nothing.
.section .text.ScrollingStripPicture, "ax", @progbits
.globl ScrollingStripPicture
ScrollingStripPicture:
    addiu $sp, $sp, -0x28
    sw $s0, 0x20($sp)
    addu $s0, $a0, $zero
    lui $a0, 0xE300                      # 0xE3001001
    lui $v1, %hi(draw_list_end)
    lw $v1, %lo(draw_list_end)($v1)
    ori $a0, $a0, 0x1001
    lui $v0, 0xE700                      # 0xE7000000
    sw $ra, 0x24($sp)
    sw $v0, 0x0($v1)
    ori $v0, $zero, 0x8000
    sw $zero, 0x4($v1)
    sw $a0, 0x8($v1)
    sw $v0, 0xC($v1)
    lw $a0, 0x3C($s0)
    lhu $a1, 0x4E($s0)
    li $v0, -0x1
    lui $at, %hi(drawn_last)
    sh $v0, %lo(drawn_last)($at)
    addiu $v0, $v1, 0x8
    addiu $v1, $v1, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    jal SheetFindPicture
     addiu $a2, $sp, 0x10
    lhu $v1, 0x18($sp)
    addu $a3, $zero, $zero
1:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 2f
     nop
    addiu $a3, $a3, 0x1
    slti $v0, $a3, 0x10
    bne $v0, $zero, 1b
     sra $v1, $v1, 1
2:
    lhu $v1, 0x1A($sp)
    addu $a2, $zero, $zero
3:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 4f
     nop
    addiu $a2, $a2, 0x1
    slti $v0, $a2, 0x10
    bne $v0, $zero, 3b
     sra $v1, $v1, 1
4:
    lh $v0, 0x50($s0)
    bne $v0, $zero, 11f
     lui $v0, 0xFD50                      # 0xFD500000
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    andi $v1, $a2, 0xF
    sll $v1, $v1, 14
    sw $v0, 0x0($a0)
    lw $a1, 0x10($sp)
    lui $t2, 0x700                       # 0x07000000
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($a0)
    andi $v0, $a3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $t2
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v1, 0xC($a0)
    li $v1, 0x800
    sw $v0, 0x18($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    sw $zero, 0x14($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x4($a0)
    lhu $t0, 0x18($sp)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a1, $t0, 4
    beq $a1, $zero, 5f
     addu $t1, $v0, $zero
    addiu $v1, $a1, 0x7FF
5:
    lhu $v0, 0x1A($sp)
    mult $t0, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $a0, $v0, -0x1
    slti $v0, $a0, 0x800
    beql $v0, $zero, 6f
     li $a0, 0x7FF
6:
    andi $v0, $a0, 0xFFF
    sll $v0, $v0, 12
    beq $a1, $zero, 9f
     or $a0, $v0, $t2
    div $zero, $v1, $a1
    bne $a1, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a1, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 8f
     nop
    break 6
8:
    mflo $v0
    nop
    nop
    j 10f
     andi $v0, $v0, 0xFFF
9:
    andi $v0, $v1, 0xFFF
10:
    or $v0, $a0, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $t2, 0xE700                      # 0xE7000000
    andi $a0, $a2, 0xF
    sll $a0, $a0, 14
    sw $v0, 0x4($t1)
    andi $v0, $a3, 0xF
    sll $v0, $v0, 4
    sw $t2, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0x18($sp)
    or $a0, $a0, $v0
    lui $v0, 0xF540                      # 0xF5400000
    sw $a0, 0xC($a1)
    lui $a0, 0xF200                      # 0xF2000000
    sw $a0, 0x10($a1)
    srl $v1, $v1, 1
    addiu $v1, $v1, 0x7
    sra $v1, $v1, 3
    andi $v1, $v1, 0x1FF
    sll $v1, $v1, 9
    or $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lhu $v1, 0x18($sp)
    lui $t1, 0xF500                      # 0xF5000000
    lhu $v0, 0x1A($sp)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x14($a1)
    lhu $v0, 0x44($s0)
    ori $t1, $t1, 0x100
    lhu $v1, 0x46($s0)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x18($a1)
    lhu $v0, 0x18($sp)
    lh $a2, 0x44($s0)
    lhu $v1, 0x1A($sp)
    lh $a3, 0x46($s0)
    j 18f
     lui $t0, 0x703                       # 0x07030000
11:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    andi $v1, $a2, 0xF
    sll $v1, $v1, 14
    sw $v0, 0x0($a0)
    lw $a1, 0x10($sp)
    lui $t2, 0x700                       # 0x07000000
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($a0)
    andi $v0, $a3, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $t2
    or $v1, $v1, $v0
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a0)
    lui $v0, 0xF300                      # 0xF3000000
    sw $v1, 0xC($a0)
    li $v1, 0x800
    sw $v0, 0x18($a0)
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    sw $zero, 0x14($a0)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $a1, 0x4($a0)
    lhu $t0, 0x18($sp)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a1, $t0, 3
    beq $a1, $zero, 12f
     addu $t1, $v0, $zero
    addiu $v1, $a1, 0x7FF
12:
    lhu $v0, 0x1A($sp)
    mult $t0, $v0
    mflo $v0
    addiu $v0, $v0, 0x1
    sra $v0, $v0, 1
    addiu $a0, $v0, -0x1
    slti $v0, $a0, 0x800
    beql $v0, $zero, 13f
     li $a0, 0x7FF
13:
    andi $v0, $a0, 0xFFF
    sll $v0, $v0, 12
    beq $a1, $zero, 16f
     or $a0, $v0, $t2
    div $zero, $v1, $a1
    bne $a1, $zero, 14f
     nop
    break 7
14:
    li $at, -0x1
    bne $a1, $at, 15f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 15f
     nop
    break 6
15:
    mflo $v0
    nop
    nop
    j 17f
     andi $v0, $v0, 0xFFF
16:
    andi $v0, $v1, 0xFFF
17:
    or $v0, $a0, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $t2, 0xE700                      # 0xE7000000
    andi $a0, $a2, 0xF
    sll $a0, $a0, 14
    sw $v0, 0x4($t1)
    andi $v0, $a3, 0xF
    sll $v0, $v0, 4
    sw $t2, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0x18($sp)
    or $a0, $a0, $v0
    lui $v0, 0xF548                      # 0xF5480000
    sw $a0, 0xC($a1)
    lui $a0, 0xF200                      # 0xF2000000
    sw $a0, 0x10($a1)
    addiu $v1, $v1, 0x7
    sra $v1, $v1, 3
    andi $v1, $v1, 0x1FF
    sll $v1, $v1, 9
    or $v1, $v1, $v0
    sw $v1, 0x8($a1)
    lhu $v1, 0x18($sp)
    lui $t1, 0xF500                      # 0xF5000000
    lhu $v0, 0x1A($sp)
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    or $v1, $v1, $v0
    sw $v1, 0x14($a1)
    lhu $v0, 0x44($s0)
    ori $t1, $t1, 0x100
    lhu $v1, 0x46($s0)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x18($a1)
    lhu $v0, 0x18($sp)
    lh $a2, 0x44($s0)
    lhu $v1, 0x1A($sp)
    lh $a3, 0x46($s0)
    lui $t0, 0x73F                       # 0x073F0000
18:
    lui $a0, 0xFD10                      # 0xFD100000
    sw $a0, 0x20($a1)
    addu $v0, $v0, $a2
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 2
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    addu $v1, $v1, $a3
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    or $v0, $v0, $v1
    sw $v0, 0x1C($a1)
    lw $v1, 0x14($sp)
    ori $t0, $t0, 0xC000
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
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x28($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x34($a1)
    addiu $v0, $a1, 0x40
    sw $zero, 0x2C($a1)
    sw $t1, 0x30($a1)
    sw $v1, 0x24($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x38($a1)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x40($a1)
    addiu $v0, $a1, 0x50
    sw $zero, 0x3C($a1)
    sw $t0, 0x44($a1)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t2, 0x48($a1)
    sw $zero, 0x4C($a1)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80046CB4 ScrollingStripDrawSolid
# WHAT IT DOES: Draws the solid part of a scrolling strip.
# HOW: Loads its picture, then draws the model's list.
# Entry: the task. Exit: nothing.
.section .text.ScrollingStripDrawSolid, "ax", @progbits
.globl ScrollingStripDrawSolid
ScrollingStripDrawSolid:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal ScrollingStripPicture
     addu $s0, $a0, $zero
    jal FullModelDrawFirst
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80046CE0 ScrollingStripDrawCutOut
# WHAT IT DOES: Draws the cut out part of a scrolling strip.
# HOW: Loads its picture, then draws the model's list.
# Entry: the task. Exit: nothing.
.section .text.ScrollingStripDrawCutOut, "ax", @progbits
.globl ScrollingStripDrawCutOut
ScrollingStripDrawCutOut:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal ScrollingStripPicture
     addu $s0, $a0, $zero
    jal FullModelDrawSecond
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80046D0C ScrollingStripDrawClear
# WHAT IT DOES: Draws the see-through part of a scrolling strip.
# HOW: Loads its picture, then draws the model's list.
# Entry: the task. Exit: nothing.
.section .text.ScrollingStripDrawClear, "ax", @progbits
.globl ScrollingStripDrawClear
ScrollingStripDrawClear:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal ScrollingStripPicture
     addu $s0, $a0, $zero
    jal FullModelDrawThird
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80046D38 ScrollingStripMake
# WHAT IT DOES: Puts a scrolling strip on the course.
# HOW: Makes its task.
# Entry: the model's lists, the course, the speed both ways, the picture, whether it has 256 colors. Exit: nothing.
.section .text.ScrollingStripMake, "ax", @progbits
.globl ScrollingStripMake
ScrollingStripMake:
    addiu $sp, $sp, -0x30
    sw $s4, 0x20($sp)
    lw $s4, 0x40($sp)
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addu $s1, $a1, $zero
    sw $s2, 0x18($sp)
    addu $s2, $a2, $zero
    sw $s3, 0x1C($sp)
    addu $s3, $a3, $zero
    sw $s5, 0x24($sp)
    lw $s5, 0x44($sp)
    lui $a0, %hi(ScrollingStripLoad)
    addiu $a0, $a0, %lo(ScrollingStripLoad)
    addu $a1, $zero, $zero
    addu $a2, $zero, $zero
    sw $ra, 0x28($sp)
    jal TaskStart
     li $a3, 0xD2
    beq $v0, $zero, 1f
     nop
    sw $s0, 0x20($v0)
    sh $s1, 0x48($v0)
    sh $s2, 0x4A($v0)
    sh $s3, 0x4C($v0)
    sh $s4, 0x4E($v0)
    sh $s5, 0x50($v0)
1:
    lw $ra, 0x28($sp)
    lw $s5, 0x24($sp)
    lw $s4, 0x20($sp)
    lw $s3, 0x1C($sp)
    lw $s2, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x30
