# Models whose texture slides over them, as running water or a beam of light:
# they load their own picture before they are drawn. There are two sets of the
# routines, for plain models and for see-through ones.

.set noreorder
.set noat
.set nomacro

# @routine 80004920 SlidingTextureLoad
# WHAT IT DOES: Loads the picture of a model whose texture slides, at the place it has slid to.
# HOW: Pictures have 16 or 256 colours. The tile starts at the texture's place and is as large as the picture, so the picture wraps around; how many bits wide it is comes from its size, which is a power of two.
# Entry: the model. Exit: nothing.
.section .text.SlidingTextureLoad, "ax", @progbits
.globl SlidingTextureLoad
SlidingTextureLoad:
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
    lhu $a1, 0x4C($s0)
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
    addu $t1, $zero, $zero
1:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 2f
     nop
    addiu $t1, $t1, 0x1
    slti $v0, $t1, 0x10
    bne $v0, $zero, 1b
     sra $v1, $v1, 1
2:
    lhu $v1, 0x1A($sp)
    addu $t0, $zero, $zero
3:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 4f
     nop
    addiu $t0, $t0, 0x1
    slti $v0, $t0, 0x10
    bne $v0, $zero, 3b
     sra $v1, $v1, 1
4:
    lh $v0, 0x4E($s0)
    bne $v0, $zero, 11f
     lui $v0, 0xFD50                      # 0xFD500000
    lh $a1, 0x50($s0)
    lw $a3, 0x14($sp)
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    li $t2, 0x800
    andi $v1, $t0, 0xF
    sll $v1, $v1, 14
    sw $v0, 0x0($a0)
    lw $a2, 0x10($sp)
    lui $t3, 0x700                       # 0x07000000
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($a0)
    andi $v0, $t1, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $t3
    or $v1, $v1, $v0
    sw $v1, 0xC($a0)
    addiu $v1, $a0, 0x18
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a0)
    addiu $v0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sll $a1, $a1, 5
    sw $zero, 0x14($a0)
    sw $v0, 0x18($a0)
    sw $a2, 0x4($a0)
    lhu $a2, 0x18($sp)
    addu $t4, $a3, $a1
    srl $a0, $a2, 4
    beq $a0, $zero, 5f
     addu $a3, $v1, $zero
    addiu $t2, $a0, 0x7FF
5:
    lhu $v0, 0x1A($sp)
    mult $a2, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 6f
     li $v1, 0x7FF
6:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    beq $a0, $zero, 9f
     or $a1, $v0, $t3
    div $zero, $t2, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 8f
     nop
    break 6
8:
    mflo $v0
    nop
    nop
    j 10f
     andi $v0, $v0, 0xFFF
9:
    andi $v0, $t2, 0xFFF
10:
    or $v0, $a1, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $t2, 0xE700                      # 0xE7000000
    andi $a0, $t0, 0xF
    sll $a0, $a0, 14
    sw $v0, 0x4($a3)
    andi $v0, $t1, 0xF
    sll $v0, $v0, 4
    or $a0, $a0, $v0
    sw $t2, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0x18($sp)
    lui $v0, 0xF540                      # 0xF5400000
    lui $t0, 0xF500                      # 0xF5000000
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
    ori $t0, $t0, 0x100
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
    lui $t1, 0x703                       # 0x07030000
    lhu $v1, 0x46($s0)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x18($a1)
    lhu $v1, 0x18($sp)
    lh $a2, 0x44($s0)
    lhu $a0, 0x1A($sp)
    lh $a3, 0x46($s0)
    ori $t1, $t1, 0xC000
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
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x20($a1)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x28($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x34($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $t4, 0x24($a1)
    sw $zero, 0x2C($a1)
    sw $t0, 0x30($a1)
    addu $v1, $v1, $a2
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addu $a0, $a0, $a3
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x1C($a1)
    sw $v0, 0x38($a1)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x40($a1)
    addiu $v0, $a1, 0x50
    sw $zero, 0x3C($a1)
    j 18f
     sw $t1, 0x44($a1)
11:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    andi $v1, $t0, 0xF
    sll $v1, $v1, 14
    sw $v0, 0x0($a0)
    lw $a1, 0x10($sp)
    lui $t2, 0x700                       # 0x07000000
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($a0)
    andi $v0, $t1, 0xF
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
    lhu $a2, 0x18($sp)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a1, $a2, 3
    beq $a1, $zero, 12f
     addu $a3, $v0, $zero
    addiu $v1, $a1, 0x7FF
12:
    lhu $v0, 0x1A($sp)
    mult $a2, $v0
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
    andi $a0, $t0, 0xF
    sll $a0, $a0, 14
    sw $v0, 0x4($a3)
    andi $v0, $t1, 0xF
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
18:
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t2, 0x48($a1)
    sw $zero, 0x4C($a1)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 80004F74 SlidingDrawSolid
# WHAT IT DOES: Draws the solid part of such a model.
# HOW: Loads its picture first, then draws it as any other.
# Entry: the model. Exit: nothing.
.section .text.SlidingDrawSolid, "ax", @progbits
.globl SlidingDrawSolid
SlidingDrawSolid:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SlidingTextureLoad
     addu $s0, $a0, $zero
    jal ModelDrawFirst
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80004FA0 SlidingDrawClear
# WHAT IT DOES: Draws the clear part of such a model.
# HOW: Loads its picture first, then draws it as any other.
# Entry: the model. Exit: nothing.
.section .text.SlidingDrawClear, "ax", @progbits
.globl SlidingDrawClear
SlidingDrawClear:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SlidingTextureLoad
     addu $s0, $a0, $zero
    jal ModelDrawSecond
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80004FCC SlidingDrawLast
# WHAT IT DOES: Draws the last part of such a model.
# HOW: Loads its picture first, then draws it as any other.
# Entry: the model. Exit: nothing.
.section .text.SlidingDrawLast, "ax", @progbits
.globl SlidingDrawLast
SlidingDrawLast:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SlidingTextureLoad
     addu $s0, $a0, $zero
    jal ModelDrawThird
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80004FF8 SlidingAdd
# WHAT IT DOES: Asks for a model whose texture slides to be drawn.
# HOW: Puts each of its three lists into the view's order of drawing, if the model has it.
# Entry: the view's number, the model. Exit: nothing.
.section .text.SlidingAdd, "ax", @progbits
.globl SlidingAdd
SlidingAdd:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x20($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(SlidingDrawSolid)
    addiu $a2, $a2, %lo(SlidingDrawSolid)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(SlidingDrawClear)
    addiu $a2, $a2, %lo(SlidingDrawClear)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(SlidingDrawLast)
    addiu $a2, $a2, %lo(SlidingDrawLast)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 80005094 SlidingFadedTextureLoad
# WHAT IT DOES: Loads the picture of a model whose texture slides, at the place it has slid to.
# HOW: The same as SlidingTextureLoad, for the other set of routines. Pictures have 16 or 256 colours. The tile starts at the texture's place and is as large as the picture, so the picture wraps around; how many bits wide it is comes from its size, which is a power of two.
# Entry: the model. Exit: nothing.
.section .text.SlidingFadedTextureLoad, "ax", @progbits
.globl SlidingFadedTextureLoad
SlidingFadedTextureLoad:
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
    lhu $a1, 0x4C($s0)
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
    addu $t1, $zero, $zero
1:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 2f
     nop
    addiu $t1, $t1, 0x1
    slti $v0, $t1, 0x10
    bne $v0, $zero, 1b
     sra $v1, $v1, 1
2:
    lhu $v1, 0x1A($sp)
    addu $t0, $zero, $zero
3:
    andi $v0, $v1, 0x1
    bne $v0, $zero, 4f
     nop
    addiu $t0, $t0, 0x1
    slti $v0, $t0, 0x10
    bne $v0, $zero, 3b
     sra $v1, $v1, 1
4:
    lh $v0, 0x4E($s0)
    bne $v0, $zero, 11f
     lui $v0, 0xFD50                      # 0xFD500000
    lh $a1, 0x50($s0)
    lw $a3, 0x14($sp)
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    li $t2, 0x800
    andi $v1, $t0, 0xF
    sll $v1, $v1, 14
    sw $v0, 0x0($a0)
    lw $a2, 0x10($sp)
    lui $t3, 0x700                       # 0x07000000
    addiu $v0, $a0, 0x8
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $v0, $a0, 0x10
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($a0)
    andi $v0, $t1, 0xF
    sll $v0, $v0, 4
    or $v0, $v0, $t3
    or $v1, $v1, $v0
    sw $v1, 0xC($a0)
    addiu $v1, $a0, 0x18
    lui $v0, 0xE600                      # 0xE6000000
    sw $v0, 0x10($a0)
    addiu $v0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $v1, %lo(draw_list_end)($at)
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF300                      # 0xF3000000
    sll $a1, $a1, 5
    sw $zero, 0x14($a0)
    sw $v0, 0x18($a0)
    sw $a2, 0x4($a0)
    lhu $a2, 0x18($sp)
    addu $t4, $a3, $a1
    srl $a0, $a2, 4
    beq $a0, $zero, 5f
     addu $a3, $v1, $zero
    addiu $t2, $a0, 0x7FF
5:
    lhu $v0, 0x1A($sp)
    mult $a2, $v0
    mflo $v0
    addiu $v0, $v0, 0x3
    sra $v0, $v0, 2
    addiu $v1, $v0, -0x1
    slti $v0, $v1, 0x800
    beql $v0, $zero, 6f
     li $v1, 0x7FF
6:
    andi $v0, $v1, 0xFFF
    sll $v0, $v0, 12
    beq $a0, $zero, 9f
     or $a1, $v0, $t3
    div $zero, $t2, $a0
    bne $a0, $zero, 7f
     nop
    break 7
7:
    li $at, -0x1
    bne $a0, $at, 8f
     lui $at, 0x8000                      # 0x80000000
    bne $t2, $at, 8f
     nop
    break 6
8:
    mflo $v0
    nop
    nop
    j 10f
     andi $v0, $v0, 0xFFF
9:
    andi $v0, $t2, 0xFFF
10:
    or $v0, $a1, $v0
    lui $a1, %hi(draw_list_end)
    lw $a1, %lo(draw_list_end)($a1)
    lui $t2, 0xE700                      # 0xE7000000
    andi $a0, $t0, 0xF
    sll $a0, $a0, 14
    sw $v0, 0x4($a3)
    andi $v0, $t1, 0xF
    sll $v0, $v0, 4
    or $a0, $a0, $v0
    sw $t2, 0x0($a1)
    sw $zero, 0x4($a1)
    lhu $v1, 0x18($sp)
    lui $v0, 0xF540                      # 0xF5400000
    lui $t0, 0xF500                      # 0xF5000000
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
    ori $t0, $t0, 0x100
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
    lui $t1, 0x703                       # 0x07030000
    lhu $v1, 0x46($s0)
    andi $v0, $v0, 0xFFF
    sll $v0, $v0, 12
    andi $v1, $v1, 0xFFF
    or $v1, $v1, $a0
    or $v0, $v0, $v1
    sw $v0, 0x18($a1)
    lhu $v1, 0x18($sp)
    lh $a2, 0x44($s0)
    lhu $a0, 0x1A($sp)
    lh $a3, 0x46($s0)
    ori $t1, $t1, 0xC000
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
    lui $v0, 0xFD10                      # 0xFD100000
    sw $v0, 0x20($a1)
    lui $v0, 0xE800                      # 0xE8000000
    sw $v0, 0x28($a1)
    lui $v0, 0x700                       # 0x07000000
    sw $v0, 0x34($a1)
    lui $v0, 0xE600                      # 0xE6000000
    sw $t4, 0x24($a1)
    sw $zero, 0x2C($a1)
    sw $t0, 0x30($a1)
    addu $v1, $v1, $a2
    addiu $v1, $v1, -0x1
    sll $v1, $v1, 2
    andi $v1, $v1, 0xFFF
    sll $v1, $v1, 12
    addu $a0, $a0, $a3
    addiu $a0, $a0, -0x1
    sll $a0, $a0, 2
    andi $a0, $a0, 0xFFF
    or $v1, $v1, $a0
    sw $v1, 0x1C($a1)
    sw $v0, 0x38($a1)
    addiu $v0, $a1, 0x48
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    lui $v0, 0xF000                      # 0xF0000000
    sw $v0, 0x40($a1)
    addiu $v0, $a1, 0x50
    sw $zero, 0x3C($a1)
    j 18f
     sw $t1, 0x44($a1)
11:
    lui $a0, %hi(draw_list_end)
    lw $a0, %lo(draw_list_end)($a0)
    andi $v1, $t0, 0xF
    sll $v1, $v1, 14
    sw $v0, 0x0($a0)
    lw $a1, 0x10($sp)
    lui $t2, 0x700                       # 0x07000000
    lui $v0, 0xF550                      # 0xF5500000
    sw $v0, 0x8($a0)
    andi $v0, $t1, 0xF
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
    lhu $a2, 0x18($sp)
    addiu $v0, $a0, 0x18
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    addiu $a0, $a0, 0x20
    lui $at, %hi(draw_list_end)
    sw $a0, %lo(draw_list_end)($at)
    srl $a1, $a2, 3
    beq $a1, $zero, 12f
     addu $a3, $v0, $zero
    addiu $v1, $a1, 0x7FF
12:
    lhu $v0, 0x1A($sp)
    mult $a2, $v0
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
    andi $a0, $t0, 0xF
    sll $a0, $a0, 14
    sw $v0, 0x4($a3)
    andi $v0, $t1, 0xF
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
18:
    lui $at, %hi(draw_list_end)
    sw $v0, %lo(draw_list_end)($at)
    sw $t2, 0x48($a1)
    sw $zero, 0x4C($a1)
    lw $ra, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x28

# @routine 800056E8 SlidingFadedDrawSolid
# WHAT IT DOES: Draws the solid part of such a model.
# HOW: Loads its picture first, then draws it as any other.
# Entry: the model. Exit: nothing.
.section .text.SlidingFadedDrawSolid, "ax", @progbits
.globl SlidingFadedDrawSolid
SlidingFadedDrawSolid:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SlidingFadedTextureLoad
     addu $s0, $a0, $zero
    jal FadedModelDrawFirst
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80005714 SlidingFadedDrawClear
# WHAT IT DOES: Draws the clear part of such a model.
# HOW: Loads its picture first, then draws it as any other.
# Entry: the model. Exit: nothing.
.section .text.SlidingFadedDrawClear, "ax", @progbits
.globl SlidingFadedDrawClear
SlidingFadedDrawClear:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SlidingFadedTextureLoad
     addu $s0, $a0, $zero
    jal FadedModelDrawSecond
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 80005740 SlidingFadedDrawLast
# WHAT IT DOES: Draws the last part of such a model.
# HOW: Loads its picture first, then draws it as any other.
# Entry: the model. Exit: nothing.
.section .text.SlidingFadedDrawLast, "ax", @progbits
.globl SlidingFadedDrawLast
SlidingFadedDrawLast:
    addiu $sp, $sp, -0x18
    sw $s0, 0x10($sp)
    sw $ra, 0x14($sp)
    jal SlidingFadedTextureLoad
     addu $s0, $a0, $zero
    jal FadedModelDrawThird
     addu $a0, $s0, $zero
    lw $ra, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000576C SlidingFadedAdd
# WHAT IT DOES: Asks for a see-through model whose texture slides to be drawn.
# HOW: As SlidingAdd, with the other set of routines.
# Entry: the view's number, the model. Exit: nothing.
.section .text.SlidingFadedAdd, "ax", @progbits
.globl SlidingFadedAdd
SlidingFadedAdd:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a1, $zero
    sw $ra, 0x18($sp)
    sw $s1, 0x14($sp)
    lw $v0, 0x20($s0)
    sw $zero, 0x30($s0)
    lw $v0, 0x4($v0)
    beq $v0, $zero, 1f
     addu $s1, $a0, $zero
    andi $a0, $s1, 0xFFFF
    li $a1, 0x1
    lui $a2, %hi(SlidingFadedDrawSolid)
    addiu $a2, $a2, %lo(SlidingFadedDrawSolid)
    jal DrawAdd
     addu $a3, $s0, $zero
1:
    lw $v0, 0x20($s0)
    lw $v0, 0x8($v0)
    beq $v0, $zero, 2f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x3
    lui $a2, %hi(SlidingFadedDrawClear)
    addiu $a2, $a2, %lo(SlidingFadedDrawClear)
    jal DrawAdd
     addu $a3, $s0, $zero
2:
    lw $v0, 0x20($s0)
    lw $v0, 0xC($v0)
    beq $v0, $zero, 3f
     andi $a0, $s1, 0xFFFF
    li $a1, 0x5
    lui $a2, %hi(SlidingFadedDrawLast)
    addiu $a2, $a2, %lo(SlidingFadedDrawLast)
    jal DrawAdd
     addu $a3, $s0, $zero
3:
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20
