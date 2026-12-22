# The screen where the number of laps is chosen before a race.

.set noreorder
.set noat
.set nomacro

# @routine 80052E70 LapSelectDraw
# WHAT IT DOES: Draws the whole screen: the window with what to do, the box
#   with the laps, the marks that there are more or fewer, the course's sign.
# HOW: Windows are laid from 32 by 32 tiles 16 apart. The marks blink, and are
#   left out at 1 and at 9 laps. Once chosen, the number flickers.
# Entry: the screen, not used. Exit: nothing.
.section .text.LapSelectDraw, "ax", @progbits
.globl LapSelectDraw
LapSelectDraw:
    addiu $sp, $sp, -0x40
    sw $s4, 0x38($sp)
    lui $s4, %hi(loaded_blocks)
    addiu $s4, $s4, %lo(loaded_blocks)
    sw $a0, 0x40($sp)
    sw $ra, 0x3C($sp)
    lh $a0, 0x54($s4)
    sw $s3, 0x34($sp)
    sw $s2, 0x30($sp)
    sw $s1, 0x2C($sp)
    jal MemoryAddress
     sw $s0, 0x28($sp)
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a0, -0x84
    li $a1, 0x1C
    move $a2, $v0
    li $a3, 0x2
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x78
    li $a1, 0x1C
    move $a2, $v0
    li $a3, 0x4
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    li $s3, -0x74
1:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $s1, $s3, 16
    sra $t0, $s1, 16
    sll $a0, $t0, 16
    sra $t1, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a0, $t1
    move $s1, $t0
    li $a1, 0x1C
    move $a2, $v0
    li $a3, 0x3
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t4, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a0, $t4
    li $a1, 0x54
    move $a2, $v0
    li $a3, 0x8
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s3, $s3, 0x10
    slti $at, $s3, 0x7C
    bne $at, $zero, 1b
     nop
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    li $a0, -0x84
    li $a1, 0x54
    move $a2, $v0
    li $a3, 0x7
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, 0x78
    li $a1, 0x54
    move $a2, $v0
    li $a3, 0x9
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    li $s1, 0x2C
2:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $s0, $s1, 16
    sra $t1, $s0, 16
    sll $a1, $t1, 16
    sra $t2, $a1, 16
    li $t3, 0x20
    li $t4, 0x20
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    move $a1, $t2
    move $s0, $t1
    li $a0, -0x84
    move $a2, $v0
    li $a3, 0x5
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a1, $s0, 16
    sra $t5, $a1, 16
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    move $a1, $t5
    li $a0, 0x78
    move $a2, $v0
    li $a3, 0x6
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s1, $s1, 0x10
    slti $at, $s1, 0x5C
    bne $at, $zero, 2b
     nop
    li $s3, -0x74
    li $s2, 0x5C
    sll $s1, $s3, 16
3:
    sra $t8, $s1, 16
    move $s1, $t8
    li $s0, 0x2C
4:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s0, 16
    sra $t0, $a1, 16
    sra $t9, $a0, 16
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    move $a0, $t9
    move $a1, $t0
    move $a2, $v0
    li $a3, 0xB
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s0, $s0, 0x10
    bne $s0, $s2, 4b
     nop
    addiu $s3, $s3, 0x10
    slti $at, $s3, 0x7C
    bne $at, $zero, 3b
     sll $s1, $s3, 16
    lui $a2, %hi(lap_select_text)
    li $t3, 0x100
    li $t4, 0x7
    li $t5, 0x29
    sw $t5, 0x18($sp)
    sw $t4, 0x14($sp)
    sw $t3, 0x10($sp)
    addiu $a2, $a2, %lo(lap_select_text)
    li $a0, -0x76
    li $a1, 0x28
    jal TextDrawAlphabetColour
     move $a3, $zero
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t6, 0x20
    li $t7, 0x20
    sw $t7, 0x14($sp)
    sw $t6, 0x10($sp)
    li $a0, -0x40
    li $a1, -0x30
    move $a2, $v0
    li $a3, 0x2
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t8, 0x20
    li $t9, 0x20
    sw $t9, 0x14($sp)
    sw $t8, 0x10($sp)
    li $a0, 0x30
    li $a1, -0x30
    move $a2, $v0
    li $a3, 0x4
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    li $s2, -0x30
5:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $s1, $s2, 16
    sra $t0, $s1, 16
    sll $a0, $t0, 16
    sra $t1, $a0, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a0, $t1
    move $s1, $t0
    li $a1, -0x30
    move $a2, $v0
    li $a3, 0x3
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sra $t4, $a0, 16
    li $t5, 0x20
    li $t6, 0x20
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    move $a0, $t4
    move $a1, $zero
    move $a2, $v0
    li $a3, 0x8
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s2, $s2, 0x10
    slti $at, $s2, 0x30
    bne $at, $zero, 5b
     nop
    li $s1, -0x20
6:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $s0, $s1, 16
    sra $t7, $s0, 16
    sll $a1, $t7, 16
    sra $t8, $a1, 16
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    move $a1, $t8
    move $s0, $t7
    li $a0, -0x40
    move $a2, $v0
    li $a3, 0x5
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a1, $s0, 16
    sra $t1, $a1, 16
    li $t2, 0x20
    li $t3, 0x20
    sw $t3, 0x14($sp)
    sw $t2, 0x10($sp)
    move $a1, $t1
    li $a0, 0x30
    move $a2, $v0
    li $a3, 0x6
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s1, $s1, 0x10
    bltz $s1, 6b
     nop
    li $s2, -0x30
    li $s3, 0x30
    sll $s1, $s2, 16
7:
    sra $t4, $s1, 16
    move $s1, $t4
    li $s0, -0x20
8:
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    sll $a0, $s1, 16
    sll $a1, $s0, 16
    sra $t6, $a1, 16
    sra $t5, $a0, 16
    li $t7, 0x20
    li $t8, 0x20
    sw $t8, 0x14($sp)
    sw $t7, 0x10($sp)
    move $a0, $t5
    move $a1, $t6
    move $a2, $v0
    li $a3, 0xB
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    addiu $s0, $s0, 0x10
    bne $s0, $zero, 8b
     nop
    addiu $s2, $s2, 0x10
    bne $s2, $s3, 7b
     sll $s1, $s2, 16
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t9, 0x20
    li $t0, 0x20
    sw $t0, 0x14($sp)
    sw $t9, 0x10($sp)
    li $a0, -0x40
    move $a1, $zero
    move $a2, $v0
    li $a3, 0x7
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lh $a0, 0x54($s4)
    jal MemoryAddress
     nop
    li $t1, 0x20
    li $t2, 0x20
    sw $t2, 0x14($sp)
    sw $t1, 0x10($sp)
    li $a0, 0x30
    move $a1, $zero
    move $a2, $v0
    li $a3, 0x9
    sw $zero, 0x18($sp)
    jal SheetSpriteDraw
     sw $zero, 0x1C($sp)
    lui $s0, %hi(scene_signal)
    addiu $s0, $s0, %lo(scene_signal)
    lw $t3, 0x0($s0)
    lui $v0, %hi(lap_count)
    bne $t3, $zero, 11f
     nop
    lh $v0, %lo(lap_count)($v0)
    li $at, 0x1
    beq $v0, $at, 9f
     lui $t4, %hi(frames_built)
    lh $t4, %lo(frames_built)($t4)
    nop
    andi $t5, $t4, 0x8
    beq $t5, $zero, 10f
     li $at, 0x9
    lh $a0, 0x50($s4)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x2A
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0xC
    lui $v0, %hi(lap_count)
    lh $v0, %lo(lap_count)($v0)
    nop
9:
    li $at, 0x9
10:
    beq $v0, $at, 11f
     lui $t6, %hi(frames_built)
    lh $t6, %lo(frames_built)($t6)
    nop
    andi $t7, $t6, 0x8
    beq $t7, $zero, 11f
     nop
    lh $a0, 0x50($s4)
    jal MemoryAddress
     nop
    li $a0, -0x30
    li $a1, -0x6
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0xD
11:
    lw $t8, 0x0($s0)
    lui $v0, %hi(lap_count)
    lh $v0, %lo(lap_count)($v0)
    beq $t8, $zero, 12f
     lui $t9, %hi(frames_built)
    lh $t9, %lo(frames_built)($t9)
    li $a0, -0x30
    andi $t0, $t9, 0x1
    beq $t0, $zero, 12f
     li $a1, -0x18
    sll $t1, $v0, 2
    lui $a2, %hi(lap_texts)
    addu $a2, $a2, $t1
    lw $a2, %lo(lap_texts)($a2)
    li $t2, 0x100
    li $t3, 0x29
    sw $t3, 0x18($sp)
    sw $t2, 0x10($sp)
    move $a3, $zero
    jal TextDrawAlphabetColour
     sw $zero, 0x14($sp)
    b 13f
     lh $a0, 0x38($s4)
12:
    sll $t4, $v0, 2
    lui $a2, %hi(lap_texts)
    addu $a2, $a2, $t4
    lw $a2, %lo(lap_texts)($a2)
    li $t5, 0x100
    li $t6, 0x5
    li $t7, 0x29
    sw $t7, 0x18($sp)
    sw $t6, 0x14($sp)
    sw $t5, 0x10($sp)
    li $a0, -0x30
    li $a1, -0x18
    jal TextDrawAlphabetColour
     move $a3, $zero
    lh $a0, 0x38($s4)
13:
    jal MemoryAddress
     nop
    li $a0, -0x54
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x5D
    lh $a0, 0x38($s4)
    jal MemoryAddress
     nop
    li $a0, 0x4
    li $a1, -0x60
    move $a2, $v0
    jal SpriteDraw
     li $a3, 0x5E
    lh $a0, 0x3A($s4)
    jal MemoryAddress
     nop
    lui $s1, %hi(course)
    addiu $s1, $s1, %lo(course)
    lh $t8, 0x0($s1)
    lui $s0, %hi(course_name_images)
    addiu $s0, $s0, %lo(course_name_images)
    sll $t9, $t8, 1
    addu $t0, $s0, $t9
    lhu $a3, 0x0($t0)
    li $a0, -0x4C
    li $a1, -0x5C
    jal SpriteDraw
     move $a2, $v0
    lh $a0, 0x3A($s4)
    jal MemoryAddress
     nop
    lh $t1, 0x0($s1)
    li $a0, 0x4
    sll $t2, $t1, 1
    addu $t3, $s0, $t2
    lh $a3, 0x0($t3)
    li $a1, -0x5C
    addiu $a3, $a3, 0x1
    andi $t4, $a3, 0xFFFF
    move $a3, $t4
    jal SpriteDraw
     move $a2, $v0
    lw $ra, 0x3C($sp)
    lw $s0, 0x28($sp)
    lw $s1, 0x2C($sp)
    lw $s2, 0x30($sp)
    lw $s3, 0x34($sp)
    lw $s4, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 80053604 LapSelectUpdate
# WHAT IT DOES: Runs the screen's picture.
# HOW: Only asks to be drawn; the choosing is done elsewhere.
# Entry: the screen. Exit: nothing.
.section .text.LapSelectUpdate, "ax", @progbits
.globl LapSelectUpdate
LapSelectUpdate:
    addiu $sp, $sp, -0x18
    move $a2, $a0
    sw $ra, 0x14($sp)
    lui $a0, %hi(front_draw_list)
    lui $a1, %hi(LapSelectDraw)
    addiu $a1, $a1, %lo(LapSelectDraw)
    jal DrawQueueAdd
     addiu $a0, $a0, %lo(front_draw_list)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80053634 LapSelectInit
# WHAT IT DOES: Starts the screen's picture.
# HOW: It runs from the next frame on.
# Entry: the screen. Exit: nothing.
.section .text.LapSelectInit, "ax", @progbits
.globl LapSelectInit
LapSelectInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a1, %hi(LapSelectUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(LapSelectUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop
