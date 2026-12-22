# The box that bursts open: when it is opened its figure is hidden and seven
# pictures are shown in its place. There are two boxes, each with a palette.

.set noreorder
.set noat
.set nomacro

# @routine 80007560 TownBoxBurstDraw
# WHAT IT DOES: Draws one frame of the burst.
# HOW: Loads the picture and its palette, makes the matrix once, points segment 2 at the frame's vertices and runs
#   the list that draws them.
# Entry: the task's work. Exit: nothing.
.section .text.TownBoxBurstDraw, "ax", @progbits
.globl TownBoxBurstDraw
TownBoxBurstDraw:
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
    lw $a0, 0x8($s0)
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
    lhu $a1, 0x10($s0)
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
    lhu $v0, 0x12($s0)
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
    lhu $v0, 0x10($s0)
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
    lhu $v0, 0x10($s0)
    lhu $v1, 0x12($s0)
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
    lw $v1, 0xC($s0)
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
    lw $v1, 0x34($s0)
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
     sw $v0, 0x34($s0)
    addiu $a0, $s0, 0x14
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
    lw $a0, 0x38($s0)
    lui $v1, 0xDA38                      # 0xDA380003
    ori $v1, $v1, 0x3
    sw $v1, 0x18($v0)
    sw $a0, 0x14($v0)
    lw $a0, 0x34($s0)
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
    lui $v1, %hi(town_box_burst_list)
    addiu $v1, $v1, %lo(town_box_burst_list)
    sw $v1, 0x24($v0)
    sw $a0, 0x1C($v0)
8:
    lw $ra, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 800078C4 TownBoxBurstLoad
# WHAT IT DOES: Loads what a box's burst needs.
# HOW: The sheet and the vertices are the same for both boxes; the figure's number tells which one it is.
# Entry: the task's work. Exit: nothing.
.section .text.TownBoxBurstLoad, "ax", @progbits
.globl TownBoxBurstLoad
TownBoxBurstLoad:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    lui $a0, %hi(TownBoxBurstEnd)
    addiu $a0, $a0, %lo(TownBoxBurstEnd)
    sw $ra, 0x14($sp)
    jal TaskSetEnd
     nop
    lui $a0, 0x64                        # 0x00640000
    addiu $a0, $a0, 0x6CD0
    lui $a1, 0x64                        # 0x00640000
    addiu $a1, $a1, 0x6DF0
    jal LoadPacked
     li $a2, 0xE8
    lui $a0, 0x4A                        # 0x004A0000
    addiu $a0, $a0, -0x4B00
    lui $a1, 0x4A                        # 0x004A0000
    addiu $a1, $a1, -0x45E0
    li $a2, 0xC00
    jal LoadPacked
     sw $v0, 0x4($s0)
    lw $v1, 0x0($s0)
    sw $v0, 0x44($s0)
    lh $v1, 0xC($v1)
    li $v0, 0x3E
    bne $v1, $v0, 1f
     li $v0, 0x1
    j 2f
     sw $zero, 0x40($s0)
1:
    sw $v0, 0x40($s0)
2:
    lui $a0, %hi(TownBoxBurstReady)
    jal TaskSetStep
     addiu $a0, $a0, %lo(TownBoxBurstReady)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80007958 TownBoxBurstReady
# WHAT IT DOES: Finds the box's picture once the sheet is there.
# HOW: The first or the second of the sheet.
# Entry: the task's work. Exit: nothing.
.section .text.TownBoxBurstReady, "ax", @progbits
.globl TownBoxBurstReady
TownBoxBurstReady:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    lw $a1, 0x40($s0)
    lw $a0, 0x4($s0)
    addiu $a2, $s0, 0x8
    jal SheetFindPicture
     sltu $a1, $zero, $a1
    lui $a0, %hi(TownBoxBurstUpdate)
    addiu $a0, $a0, %lo(TownBoxBurstUpdate)
    jal TaskSetStep
     sw $zero, 0x3C($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000799C TownBoxBurstUpdate
# WHAT IT DOES: Bursts the box when it is opened.
# HOW: At the first frame of action 1 or 2 it takes the box's place at half its size; the figure is hidden for as long as
#   the action lasts. Action 1 shows the seven frames.
# Entry: the task's work. Exit: nothing.
.section .text.TownBoxBurstUpdate, "ax", @progbits
.globl TownBoxBurstUpdate
TownBoxBurstUpdate:
    addiu $sp, $sp, -0x40
    sw $s1, 0x34($sp)
    addu $s1, $a0, $zero
    addiu $a0, $sp, 0x10
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    sw $ra, 0x38($sp)
    jal memcpy
     sw $s0, 0x30($sp)
    lw $a1, 0x0($s1)
    lb $v1, 0x3C($a1)
    li $v0, 0x1
    bne $v1, $v0, 1f
     nop
    jal TaskEnd
     nop
    j 6f
     nop
1:
    lb $v0, 0x3D($a1)
    beql $v0, $zero, 5f
     sw $zero, 0x3C($s1)
    bltz $v0, 2f
     slti $v0, $v0, 0x3
    bne $v0, $zero, 3f
     nop
2:
    j 5f
     sw $zero, 0x3C($s1)
3:
    lw $v0, 0x3C($s1)
    bne $v0, $zero, 4f
     addiu $s0, $s1, 0x14
    addu $a0, $s0, $zero
    addiu $a1, $a1, 0x18
    jal memcpy
     li $a2, 0x20
    addu $a0, $s0, $zero
    li $a1, 0x1000
    li $a2, 0x1000
    jal TurnScale
     li $a3, 0x1000
4:
    lw $a0, 0x0($s1)
    jal ActorSetShown
     addu $a1, $zero, $zero
5:
    lw $v0, 0x0($s1)
    lb $v1, 0x3D($v0)
    li $v0, 0x1
    bne $v1, $v0, 6f
     nop
    lw $t0, 0x3C($s1)
    slti $v0, $t0, 0x7
    beq $v0, $zero, 6f
     addu $a0, $zero, $zero
    li $a1, 0x1
    lui $a2, %hi(TownBoxBurstDraw)
    addiu $a2, $a2, %lo(TownBoxBurstDraw)
    addu $a3, $s1, $zero
    sll $v0, $t0, 1
    lw $v1, 0x44($s1)
    addu $v0, $v0, $t0
    sll $v0, $v0, 7
    sw $zero, 0x34($s1)
    addu $v1, $v1, $v0
    jal DrawAdd
     sw $v1, 0x38($s1)
    lw $v0, 0x3C($s1)
    addiu $v0, $v0, 0x1
    sw $v0, 0x3C($s1)
6:
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80007ABC TownBoxBurstEnd
# WHAT IT DOES: Gives back the burst's memory.
# HOW: The sheet, then the vertices.
# Entry: the task's work. Exit: nothing.
.section .text.TownBoxBurstEnd, "ax", @progbits
.globl TownBoxBurstEnd
TownBoxBurstEnd:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x14($sp)
    jal BlockFree
     lw $a0, 0x4($s0)
    lw $a0, 0x44($s0)
    jal BlockFree
     sw $v0, 0x4($s0)
    sw $v0, 0x44($s0)
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
