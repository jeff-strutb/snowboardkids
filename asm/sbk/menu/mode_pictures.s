# The main menu's pictures: one for each mode, the later ones over the earlier.
# The one under the cursor is the topmost that is down.

.set noreorder
.set noat
.set nomacro

# @routine 80019800 ModePictureRaceDraw
# WHAT IT DOES: Draws the first mode's picture and the frame around all of
#   them.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. The frame is four corners and eight
#   sprites a side.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureRaceDraw, "ax", @progbits
.globl ModePictureRaceDraw
ModePictureRaceDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(mode_picture_tiles)
    move $s0, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(mode_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s1, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s2, 0x3
    lh $t6, 0x18($s0)
    sll $t8, $t7, 5
    lhu $t7, 0x20($s0)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s0)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s1
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s2, 2f
     sra $t2, $s2, 2
    addiu $at, $s2, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    addiu $s2, $s2, 0x1
    slti $at, $s2, 0x10
    bne $at, $zero, 1b
     addiu $s1, $s1, 0x2
    move $s1, $zero
    move $s3, $zero
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t7, 0x20($s0)
    lh $a0, 0x18($s0)
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    lh $t3, 0x1A($s0)
    addu $t8, $s5, $t6
    addu $t9, $t8, $s1
    lhu $a3, 0x20($t9)
    addiu $a0, $a0, 0x80
    addu $a1, $t3, $s3
    sll $t4, $a1, 16
    sll $t2, $a0, 16
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sra $a0, $t2, 16
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t7, 0x20($s0)
    lh $t2, 0x18($s0)
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    lh $a1, 0x1A($s0)
    addu $t8, $s5, $t6
    addu $t9, $t8, $s1
    lhu $a3, 0x24($t9)
    addu $a0, $t2, $s3
    addiu $a1, $a1, 0x80
    sll $t4, $a1, 16
    sll $t1, $a0, 16
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sra $a0, $t1, 16
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    addiu $s3, $s3, 0x40
    slti $at, $s3, 0x80
    bne $at, $zero, 3b
     addiu $s1, $s1, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t5, 0x20($s0)
    lh $a0, 0x18($s0)
    sll $t7, $t5, 2
    addu $t7, $t7, $t5
    sll $t7, $t7, 2
    addu $t7, $t7, $t5
    lh $a1, 0x1A($s0)
    sll $t7, $t7, 1
    addu $t6, $s5, $t7
    lhu $a3, 0x28($t6)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t3, $a1, 16
    sll $t2, $a0, 16
    li $t8, 0x100
    sw $t8, 0x14($sp)
    sra $a0, $t2, 16
    sra $a1, $t3, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFull
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, -0x4
    sll $t2, $a1, 16
    sll $t9, $a0, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    sra $a0, $t9, 16
    sra $a1, $t2, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x33
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, -0x4
    addiu $a1, $a1, 0x8C
    sll $t6, $a1, 16
    sll $t5, $a0, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t5, 16
    sra $a1, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x38
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x8C
    addiu $a1, $a1, -0x4
    sll $t3, $a1, 16
    sll $t2, $a0, 16
    li $t5, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x35
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addiu $a0, $a0, 0x8C
    addiu $a1, $a1, 0x8C
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t2, 0x20
    li $t1, 0x20
    sw $t1, 0x14($sp)
    sw $t2, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x3A
    move $s1, $zero
    li $s2, 0x80
4:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t3, 0x18($s0)
    lh $a1, 0x1A($s0)
    addu $a0, $t3, $s1
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, -0x4
    sll $t7, $a1, 16
    sll $t4, $a0, 16
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t7, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x34
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $t0, 0x18($s0)
    lh $a1, 0x1A($s0)
    addu $a0, $t0, $s1
    addiu $a0, $a0, 0xC
    addiu $a1, $a1, 0x8C
    sll $t3, $a1, 16
    sll $t2, $a0, 16
    li $t5, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t5, 0x10($sp)
    sra $a0, $t2, 16
    sra $a1, $t3, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x39
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $t9, 0x1A($s0)
    addiu $a0, $a0, -0x4
    addu $a1, $t9, $s1
    addiu $a1, $a1, 0xC
    sll $t0, $a1, 16
    sll $t6, $a0, 16
    li $t1, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t1, 0x10($sp)
    sra $a0, $t6, 16
    sra $a1, $t0, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x36
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lh $a0, 0x18($s0)
    lh $t7, 0x1A($s0)
    addiu $a0, $a0, 0x8C
    addu $a1, $t7, $s1
    addiu $a1, $a1, 0xC
    sll $t6, $a1, 16
    sll $t4, $a0, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    sra $a0, $t4, 16
    sra $a1, $t6, 16
    sw $zero, 0x1C($sp)
    sw $zero, 0x18($sp)
    move $a2, $v0
    jal SheetSpriteDraw
     li $a3, 0x37
    addiu $s1, $s1, 0x10
    bne $s1, $s2, 4b
     nop
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80019CD8 ModePictureRaceUpdate
# WHAT IT DOES: Moves the first mode's picture: in from the right, up and
#   down with the cursor, out to the right once a mode is chosen.
# HOW: On its first frame it makes the text board; once in place, the cursor,
#   the text, the heading and the money. It counts itself in scene_signal when
#   it rests, so that the menu knows when all stand still. When out it sets
#   the menu's stage to 2.
# Entry: the picture. Exit: nothing; it frees itself at the end.
# @table 800E0AE8 ModePictureRaceUpdate_table
.section .text.ModePictureRaceUpdate, "ax", @progbits
.globl ModePictureRaceUpdate
ModePictureRaceUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v1, %hi(menu_mode)
    lbu $v1, %lo(menu_mode)($v1)
    lhu $a1, 0x20($a0)
    move $a3, $a0
    slt $at, $v1, $a1
    bne $at, $zero, 1f
     nop
    lbu $t6, 0x22($a0)
    nop
    beq $t6, $zero, 1f
     nop
    lh $t7, 0x1A($a0)
    li $at, -0x48
    beq $t7, $at, 1f
     li $t8, 0x2
    sb $t8, 0x22($a0)
    b 3f
     andi $v0, $t8, 0xFF
1:
    lbu $v0, 0x22($a3)
    slt $at, $v1, $a1
    beq $at, $zero, 2f
     nop
    beq $v0, $zero, 2f
     nop
    lh $t9, 0x1A($a3)
    li $at, -0x140
    beq $t9, $at, 2f
     li $t1, 0x1
    sb $t1, 0x22($a3)
    b 3f
     andi $v0, $t1, 0xFF
2:
    beq $v0, $zero, 3f
     slti $at, $v0, 0x4
    beq $at, $zero, 3f
     li $t0, 0x3
    sb $t0, 0x22($a3)
    andi $v0, $t0, 0xFF
3:
    sltiu $at, $v0, 0x6
    beq $at, $zero, 16f
     li $t0, 0x3
    sll $t2, $v0, 2
    lui $at, %hi(ModePictureRaceUpdate_table)
    addu $at, $at, $t2
    lw $t2, %lo(ModePictureRaceUpdate_table)($at)
    nop
    jr $t2
     nop
4:
    lh $t3, 0x18($a3)
    lbu $v1, 0x23($a3)
    addiu $t4, $t3, -0x20
    bne $v1, $zero, 5f
     sh $t4, 0x18($a3)
    lui $a0, %hi(ModeBoardInit)
    addiu $a0, $a0, %lo(ModeBoardInit)
    move $a1, $zero
    li $a2, 0x63
    jal ObjectMake
     sw $a3, 0x18($sp)
    lw $a3, 0x18($sp)
    li $t0, 0x3
    lbu $v1, 0x23($a3)
    nop
5:
    lh $t6, 0x18($a3)
    addiu $t5, $v1, 0x1
    slti $at, $t6, -0x7
    beq $at, $zero, 6f
     sb $t5, 0x23($a3)
    li $t7, -0x8
    sh $t7, 0x18($a3)
    sb $t0, 0x22($a3)
    lui $a0, %hi(ModeCursorInit)
    addiu $a0, $a0, %lo(ModeCursorInit)
    sw $a3, 0x18($sp)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $at, %hi(menu_object_a)
    lui $a0, %hi(ModeTextInit)
    sw $v0, %lo(menu_object_a)($at)
    addiu $a0, $a0, %lo(ModeTextInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(ModeHeadingInit)
    addiu $a0, $a0, %lo(ModeHeadingInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lui $a0, %hi(ModeMoneyInit)
    addiu $a0, $a0, %lo(ModeMoneyInit)
    move $a1, $zero
    jal ObjectMake
     li $a2, 0x64
    lw $a3, 0x18($sp)
    nop
6:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
7:
    lh $t8, 0x1A($a3)
    li $t2, -0x140
    addiu $t9, $t8, -0x24
    sh $t9, 0x1A($a3)
    lh $t1, 0x1A($a3)
    nop
    slti $at, $t1, -0x13F
    beq $at, $zero, 8f
     nop
    sh $t2, 0x1A($a3)
    sb $t0, 0x22($a3)
8:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
9:
    lh $t3, 0x1A($a3)
    li $t6, -0x48
    addiu $t4, $t3, 0x24
    sh $t4, 0x1A($a3)
    lh $t5, 0x1A($a3)
    nop
    slti $at, $t5, -0x48
    bne $at, $zero, 10f
     nop
    sh $t6, 0x1A($a3)
    sb $t0, 0x22($a3)
10:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
11:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t7, 0x0($v0)
    lui $t9, %hi(riders+0x8)
    addiu $t8, $t7, 0x1
    sw $t8, 0x0($v0)
    lbu $t9, %lo(riders+0x8)($t9)
    li $at, 0x1
    bne $t9, $at, 12f
     li $t1, 0x4
    sb $t1, 0x22($a3)
12:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
13:
    lh $t2, 0x18($a3)
    li $t5, 0x5
    addiu $t3, $t2, 0x20
    sh $t3, 0x18($a3)
    lh $t4, 0x18($a3)
    nop
    slti $at, $t4, 0xA0
    bne $at, $zero, 14f
     nop
    sb $t5, 0x22($a3)
14:
    lbu $v0, 0x22($a3)
    b 17f
     li $at, 0x5
15:
    li $t6, 0x2
    lui $at, %hi(riders+0x8)
    sb $t6, %lo(riders+0x8)($at)
    lbu $v0, 0x22($a3)
    nop
16:
    li $at, 0x5
17:
    bne $v0, $at, 18f
     lui $t7, %hi(riders+0x8)
    lbu $t7, %lo(riders+0x8)($t7)
    li $at, 0x2
    bne $t7, $at, 18f
     nop
    jal ObjectFree
     move $a0, $a3
    b 19f
     lw $ra, 0x14($sp)
18:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(ModePictureRaceDraw)
    addiu $a1, $a1, %lo(ModePictureRaceDraw)
    addiu $a0, $a0, %lo(front_draw_list)
    jal DrawQueueAdd
     move $a2, $a3
    lw $ra, 0x14($sp)
19:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ModePictureRaceUpdate_table, "a", @progbits
ModePictureRaceUpdate_table:
    .word 4b
    .word 7b
    .word 9b
    .word 11b
    .word 13b
    .word 15b

# @routine 80019FAC ModePictureRaceInit
# WHAT IT DOES: Sets up the first mode's picture, right of the screen.
# HOW: Its place and state, then on as ModePictureRaceUpdate.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureRaceInit, "ax", @progbits
.globl ModePictureRaceInit
ModePictureRaceInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, 0x94
    li $t7, -0x48
    li $t8, -0x8
    li $t9, -0x74
    lui $a1, %hi(ModePictureRaceUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sh $t9, 0x1E($a0)
    sh $zero, 0x20($a0)
    sb $zero, 0x23($a0)
    sb $zero, 0x22($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModePictureRaceUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80019FFC ModePictureSkillDraw
# WHAT IT DOES: Draws the skill games' picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureSkillDraw, "ax", @progbits
.globl ModePictureSkillDraw
ModePictureSkillDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(mode_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(mode_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001A270 ModePictureSkillUpdate
# WHAT IT DOES: Moves the skill games' picture with the cursor, and out to
#   the right once a mode is chosen.
# HOW: Down when the cursor is on its mode or a later one, up when it is not.
#   It counts itself in scene_signal when it rests.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0B00 ModePictureSkillUpdate_table
.section .text.ModePictureSkillUpdate, "ax", @progbits
.globl ModePictureSkillUpdate
ModePictureSkillUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 15f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(ModePictureSkillUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(ModePictureSkillUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
10:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t9, 0x0($v0)
    lui $t1, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v0)
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x1
    bne $t1, $at, 12f
     nop
    lh $t2, 0x1A($a2)
    li $at, -0x140
    bne $t2, $at, 11f
     li $t4, 0x4
    li $t3, 0x5
    b 12f
     sb $t3, 0x1E($a2)
11:
    sb $t4, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
13:
    lh $t5, 0x18($a2)
    li $t8, 0x5
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0xA0
    bne $at, $zero, 14f
     nop
    sb $t8, 0x1E($a2)
14:
    lbu $v0, 0x1E($a2)
    nop
15:
    li $at, 0x5
16:
    bne $v0, $at, 17f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 18f
     lw $ra, 0x14($sp)
17:
    lui $a1, %hi(ModePictureSkillDraw)
    addiu $a1, $a1, %lo(ModePictureSkillDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
18:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ModePictureSkillUpdate_table, "a", @progbits
ModePictureSkillUpdate_table:
    .word 15b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 15b

# @routine 8001A44C ModePictureSkillInit
# WHAT IT DOES: Sets up the skill games' picture, above the screen.
# HOW: Its place and which picture it shows, then on as ModePictureSkillUpdate.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureSkillInit, "ax", @progbits
.globl ModePictureSkillInit
ModePictureSkillInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x1
    lui $a1, %hi(ModePictureSkillUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModePictureSkillUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001A490 ModePictureTimeAttackDraw
# WHAT IT DOES: Draws the time attack's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureTimeAttackDraw, "ax", @progbits
.globl ModePictureTimeAttackDraw
ModePictureTimeAttackDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(mode_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(mode_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001A704 ModePictureTimeAttackUpdate
# WHAT IT DOES: Moves the time attack's picture with the cursor, and out to
#   the right once a mode is chosen.
# HOW: Down when the cursor is on its mode or a later one, up when it is not.
#   It counts itself in scene_signal when it rests.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0B18 ModePictureTimeAttackUpdate_table
.section .text.ModePictureTimeAttackUpdate, "ax", @progbits
.globl ModePictureTimeAttackUpdate
ModePictureTimeAttackUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 15f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(ModePictureTimeAttackUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(ModePictureTimeAttackUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
10:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t9, 0x0($v0)
    lui $t1, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v0)
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x1
    bne $t1, $at, 12f
     nop
    lh $t2, 0x1A($a2)
    li $at, -0x140
    bne $t2, $at, 11f
     li $t4, 0x4
    li $t3, 0x5
    b 12f
     sb $t3, 0x1E($a2)
11:
    sb $t4, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
13:
    lh $t5, 0x18($a2)
    li $t8, 0x5
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0xA0
    bne $at, $zero, 14f
     nop
    sb $t8, 0x1E($a2)
14:
    lbu $v0, 0x1E($a2)
    nop
15:
    li $at, 0x5
16:
    bne $v0, $at, 17f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 18f
     lw $ra, 0x14($sp)
17:
    lui $a1, %hi(ModePictureTimeAttackDraw)
    addiu $a1, $a1, %lo(ModePictureTimeAttackDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
18:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ModePictureTimeAttackUpdate_table, "a", @progbits
ModePictureTimeAttackUpdate_table:
    .word 15b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 15b

# @routine 8001A8E0 ModePictureTimeAttackInit
# WHAT IT DOES: Sets up the time attack's picture, above the screen.
# HOW: Its place and which picture it shows, then on as ModePictureTimeAttackUpdate.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureTimeAttackInit, "ax", @progbits
.globl ModePictureTimeAttackInit
ModePictureTimeAttackInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x2
    lui $a1, %hi(ModePictureTimeAttackUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModePictureTimeAttackUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001A924 ModePictureShopDraw
# WHAT IT DOES: Draws the board shop's picture.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureShopDraw, "ax", @progbits
.globl ModePictureShopDraw
ModePictureShopDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(mode_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(mode_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001AB98 ModePictureShopUpdate
# WHAT IT DOES: Moves the board shop's picture with the cursor, and out to
#   the right once a mode is chosen.
# HOW: Down when the cursor is on its mode or a later one, up when it is not.
#   It counts itself in scene_signal when it rests.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0B30 ModePictureShopUpdate_table
.section .text.ModePictureShopUpdate, "ax", @progbits
.globl ModePictureShopUpdate
ModePictureShopUpdate:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 15f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(ModePictureShopUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(ModePictureShopUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    li $t4, -0x140
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     nop
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
10:
    lui $v0, %hi(scene_signal)
    addiu $v0, $v0, %lo(scene_signal)
    lw $t9, 0x0($v0)
    lui $t1, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($v0)
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x1
    bne $t1, $at, 12f
     nop
    lh $t2, 0x1A($a2)
    li $at, -0x140
    bne $t2, $at, 11f
     li $t4, 0x4
    li $t3, 0x5
    b 12f
     sb $t3, 0x1E($a2)
11:
    sb $t4, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
13:
    lh $t5, 0x18($a2)
    li $t8, 0x5
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0xA0
    bne $at, $zero, 14f
     nop
    sb $t8, 0x1E($a2)
14:
    lbu $v0, 0x1E($a2)
    nop
15:
    li $at, 0x5
16:
    bne $v0, $at, 17f
     lui $a0, %hi(front_draw_list)
    jal ObjectFree
     move $a0, $a2
    b 18f
     lw $ra, 0x14($sp)
17:
    lui $a1, %hi(ModePictureShopDraw)
    addiu $a1, $a1, %lo(ModePictureShopDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
18:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ModePictureShopUpdate_table, "a", @progbits
ModePictureShopUpdate_table:
    .word 15b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 15b

# @routine 8001AD74 ModePictureShopInit
# WHAT IT DOES: Sets up the board shop's picture, above the screen.
# HOW: Its place and which picture it shows, then on as ModePictureShopUpdate.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureShopInit, "ax", @progbits
.globl ModePictureShopInit
ModePictureShopInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x3
    lui $a1, %hi(ModePictureShopUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModePictureShopUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8001ADB8 ModePictureSaveDraw
# WHAT IT DOES: Draws the picture of saving the game.
# HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
#   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureSaveDraw, "ax", @progbits
.globl ModePictureSaveDraw
ModePictureSaveDraw:
    addiu $sp, $sp, -0x40
    sw $s5, 0x38($sp)
    sw $s4, 0x34($sp)
    sw $s2, 0x2C($sp)
    sw $s1, 0x28($sp)
    sw $s0, 0x24($sp)
    lui $s4, %hi(loaded_blocks)
    lui $s5, %hi(mode_picture_tiles)
    move $s1, $a0
    sw $ra, 0x3C($sp)
    sw $s3, 0x30($sp)
    addiu $s5, $s5, %lo(mode_picture_tiles)
    addiu $s4, $s4, %lo(loaded_blocks)
    move $s0, $zero
    move $s2, $zero
1:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    andi $t7, $s0, 0x3
    lh $t6, 0x18($s1)
    sll $t8, $t7, 5
    lhu $t7, 0x1C($s1)
    addu $a0, $t6, $t8
    sll $t6, $t7, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 2
    addu $t6, $t6, $t7
    sll $t6, $t6, 1
    sll $t9, $a0, 16
    lh $t1, 0x1A($s1)
    sra $t0, $t9, 16
    addu $t8, $s5, $t6
    addu $t9, $t8, $s2
    lhu $a3, 0x0($t9)
    move $a0, $t0
    bgez $s0, 2f
     sra $t2, $s0, 2
    addiu $at, $s0, 0x3
    sra $t2, $at, 2
2:
    sll $t3, $t2, 5
    addu $a1, $t1, $t3
    sll $t4, $a1, 16
    li $t1, 0x49
    li $t2, 0xA0
    li $t0, 0x100
    sw $t0, 0x14($sp)
    sw $t2, 0x18($sp)
    sw $t1, 0x1C($sp)
    sra $a1, $t4, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s0, $s0, 0x1
    slti $at, $s0, 0x10
    bne $at, $zero, 1b
     addiu $s2, $s2, 0x2
    move $s2, $zero
    move $s3, $zero
    li $s0, 0x80
3:
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t8, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t9, $t8, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 2
    addu $t9, $t9, $t8
    sll $t9, $t9, 1
    addu $t0, $s5, $t9
    lh $t5, 0x1A($s1)
    addu $t2, $t0, $s2
    lhu $a3, 0x20($t2)
    addiu $a0, $a0, 0x80
    sll $t3, $a0, 16
    sra $a0, $t3, 16
    addu $a1, $t5, $s3
    sll $t7, $a1, 16
    li $t3, 0xA0
    li $t1, 0x100
    li $t4, 0x49
    sw $t4, 0x1C($sp)
    sw $t1, 0x14($sp)
    sw $t3, 0x18($sp)
    sra $a1, $t7, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t0, 0x1C($s1)
    lh $t5, 0x18($s1)
    sll $t2, $t0, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 2
    addu $t2, $t2, $t0
    sll $t2, $t2, 1
    addu $t1, $s5, $t2
    lh $a1, 0x1A($s1)
    addu $t3, $t1, $s2
    lhu $a3, 0x24($t3)
    addu $a0, $t5, $s3
    sll $t7, $a0, 16
    sra $a0, $t7, 16
    addiu $a1, $a1, 0x80
    sll $t8, $a1, 16
    li $t7, 0x49
    li $t5, 0xA0
    li $t4, 0x100
    sw $t4, 0x14($sp)
    sw $t5, 0x18($sp)
    sw $t7, 0x1C($sp)
    sra $a1, $t8, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    addiu $s3, $s3, 0x40
    bne $s3, $s0, 3b
     addiu $s2, $s2, 0x2
    lh $a0, 0x42($s4)
    jal MemoryAddress
     nop
    lhu $t2, 0x1C($s1)
    lh $a0, 0x18($s1)
    sll $t1, $t2, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 2
    addu $t1, $t1, $t2
    sll $t1, $t1, 1
    lh $a1, 0x1A($s1)
    addu $t3, $s5, $t1
    lhu $a3, 0x28($t3)
    addiu $a0, $a0, 0x80
    addiu $a1, $a1, 0x80
    sll $t9, $a1, 16
    sll $t6, $a0, 16
    li $t4, 0x100
    li $t5, 0xA0
    li $t7, 0x49
    sw $t7, 0x1C($sp)
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sra $a0, $t6, 16
    sra $a1, $t9, 16
    sw $zero, 0x10($sp)
    jal SheetSpriteDrawFullInWindow
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x24($sp)
    lw $s1, 0x28($sp)
    lw $s2, 0x2C($sp)
    lw $s3, 0x30($sp)
    lw $s4, 0x34($sp)
    lw $s5, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8001B02C ModePictureSaveUpdate
# WHAT IT DOES: Moves the picture of saving the game with the cursor, and out
#   to the right once a mode is chosen.
# HOW: As the others. The last to run, it first sets the count in scene_signal
#   back to 0.
# Entry: the picture. Exit: nothing; it frees itself when it is out.
# @table 800E0B48 ModePictureSaveUpdate_table
.section .text.ModePictureSaveUpdate, "ax", @progbits
.globl ModePictureSaveUpdate
ModePictureSaveUpdate:
    lui $a1, %hi(scene_signal)
    addiu $a1, $a1, %lo(scene_signal)
    addiu $sp, $sp, -0x18
    sw $zero, 0x0($a1)
    sw $ra, 0x14($sp)
    lui $v0, %hi(menu_mode)
    lbu $v0, %lo(menu_mode)($v0)
    lhu $v1, 0x1C($a0)
    move $a2, $a0
    slt $at, $v0, $v1
    bne $at, $zero, 2f
     slt $at, $v0, $v1
    lh $t6, 0x1A($a0)
    li $at, -0x48
    beq $t6, $at, 1f
     li $t7, 0x2
    sb $t7, 0x1E($a0)
    b 4f
     andi $v0, $t7, 0xFF
1:
    slt $at, $v0, $v1
2:
    beq $at, $zero, 3f
     nop
    lh $t8, 0x1A($a2)
    li $at, -0x140
    beq $t8, $at, 3f
     li $t9, 0x1
    sb $t9, 0x1E($a2)
    b 4f
     andi $v0, $t9, 0xFF
3:
    lbu $v0, 0x1E($a2)
    li $v1, 0x3
    slti $at, $v0, 0x4
    beq $at, $zero, 5f
     sltiu $at, $v0, 0x6
    sb $v1, 0x1E($a2)
    andi $v0, $v1, 0xFF
4:
    sltiu $at, $v0, 0x6
5:
    beq $at, $zero, 15f
     li $v1, 0x3
    sll $t0, $v0, 2
    lui $at, %hi(ModePictureSaveUpdate_table)
    addu $at, $at, $t0
    lw $t0, %lo(ModePictureSaveUpdate_table)($at)
    nop
    jr $t0
     nop
6:
    lh $t1, 0x1A($a2)
    nop
    addiu $t2, $t1, -0x24
    sh $t2, 0x1A($a2)
    lh $t3, 0x1A($a2)
    nop
    slti $at, $t3, -0x13F
    beq $at, $zero, 7f
     li $t4, -0x140
    sh $t4, 0x1A($a2)
    sb $v1, 0x1E($a2)
7:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
8:
    lh $t5, 0x1A($a2)
    li $t8, -0x48
    addiu $t6, $t5, 0x24
    sh $t6, 0x1A($a2)
    lh $t7, 0x1A($a2)
    nop
    slti $at, $t7, -0x48
    bne $at, $zero, 9f
     nop
    sh $t8, 0x1A($a2)
    sb $v1, 0x1E($a2)
9:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
10:
    lw $t9, 0x0($a1)
    lui $t1, %hi(riders+0x8)
    addiu $t0, $t9, 0x1
    sw $t0, 0x0($a1)
    lbu $t1, %lo(riders+0x8)($t1)
    li $at, 0x1
    bne $t1, $at, 12f
     nop
    lh $t2, 0x1A($a2)
    li $at, -0x140
    bne $t2, $at, 11f
     li $t4, 0x4
    li $t3, 0x5
    b 12f
     sb $t3, 0x1E($a2)
11:
    sb $t4, 0x1E($a2)
12:
    lbu $v0, 0x1E($a2)
    b 16f
     li $at, 0x5
13:
    lh $t5, 0x18($a2)
    li $t8, 0x5
    addiu $t6, $t5, 0x20
    sh $t6, 0x18($a2)
    lh $t7, 0x18($a2)
    nop
    slti $at, $t7, 0xA0
    bne $at, $zero, 14f
     nop
    sb $t8, 0x1E($a2)
14:
    lbu $v0, 0x1E($a2)
    nop
15:
    li $at, 0x5
16:
    bne $v0, $at, 17f
     nop
    jal ObjectFree
     move $a0, $a2
    b 18f
     lw $ra, 0x14($sp)
17:
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(ModePictureSaveDraw)
    addiu $a1, $a1, %lo(ModePictureSaveDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
18:
    addiu $sp, $sp, 0x18
    jr $ra
     nop
.section .rodata.ModePictureSaveUpdate_table, "a", @progbits
ModePictureSaveUpdate_table:
    .word 15b
    .word 6b
    .word 8b
    .word 10b
    .word 13b
    .word 15b

# @routine 8001B210 ModePictureSaveInit
# WHAT IT DOES: Sets up the picture of saving the game, above the screen.
# HOW: Its place and which picture it shows, then on as ModePictureSaveUpdate.
# Entry: the picture. Exit: nothing.
.section .text.ModePictureSaveInit, "ax", @progbits
.globl ModePictureSaveInit
ModePictureSaveInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    li $t6, -0x8
    li $t7, -0x140
    li $t8, 0x4
    lui $a1, %hi(ModePictureSaveUpdate)
    sh $t6, 0x18($a0)
    sh $t7, 0x1A($a0)
    sh $t8, 0x1C($a0)
    sb $zero, 0x1F($a0)
    sb $zero, 0x1E($a0)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(ModePictureSaveUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
