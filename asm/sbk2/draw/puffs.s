# Puffs: small sprites that appear at a figure or a rider, move in a way of
# their own and are gone after a while. Seven ways: still, growing and
# shrinking, four in a ring, flying up, sinking, rising and fading, swinging.

.set noreorder
.set noat
.set nomacro

# @routine 8000A440 PuffMakePlain
# WHAT IT DOES: Makes a puff that is not rolled. Nothing is known to reach it.
# HOW: Hands on with task kind 0, id 0 and no roll.
# Entry: the figure, the view, the animation, the time, the place from the figure, the size, the flip. Exit: 1 when one was made.
.section .text.PuffMakePlain, "ax", @progbits
.globl PuffMakePlain
PuffMakePlain:
    addiu $sp, $sp, -0x30
    lw $v1, 0x40($sp)
    lw $t0, 0x44($sp)
    lw $v0, 0x48($sp)
    sll $a1, $a1, 16
    sll $a2, $a2, 16
    sll $a3, $a3, 16
    sra $a1, $a1, 16
    sra $a2, $a2, 16
    sra $a3, $a3, 16
    sw $ra, 0x28($sp)
    sw $zero, 0x1C($sp)
    sw $zero, 0x20($sp)
    sw $zero, 0x24($sp)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sw $v1, 0x10($sp)
    sw $t0, 0x14($sp)
    jal PuffMake
     sw $v0, 0x18($sp)
    lw $ra, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8000A49C PuffMake
# WHAT IT DOES: Makes a puff that stays with where a figure stands.
# HOW: Hands on.
# Entry: as PuffMakePlain, then the task's kind and id, the roll. Exit: 1 when one was made.
.section .text.PuffMake, "ax", @progbits
.globl PuffMake
PuffMake:
    addiu $sp, $sp, -0x38
    lw $t0, 0x48($sp)
    lw $t1, 0x4C($sp)
    lw $v0, 0x50($sp)
    lw $v1, 0x5C($sp)
    lbu $t2, 0x57($sp)
    lbu $t3, 0x5B($sp)
    sll $a1, $a1, 16
    sll $a2, $a2, 16
    sll $a3, $a3, 16
    sra $a1, $a1, 16
    sra $a2, $a2, 16
    sra $a3, $a3, 16
    sw $ra, 0x30($sp)
    sw $zero, 0x28($sp)
    sll $v0, $v0, 24
    sra $v0, $v0, 24
    sll $v1, $v1, 16
    sra $v1, $v1, 16
    sw $t0, 0x10($sp)
    sw $t1, 0x14($sp)
    sw $v0, 0x18($sp)
    sw $t2, 0x1C($sp)
    sw $t3, 0x20($sp)
    jal PuffMakeOn
     sw $v1, 0x24($sp)
    lw $ra, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8000A510 PuffMakeOn
# WHAT IT DOES: Makes a puff.
# HOW: The animation's way chooses the task. When there is no task left for way 3 or 5 it goes on and tries the next way,
#   which finds none either.
# Entry: as PuffMake, then whether it goes with the figure's first bone. Exit: 1 when one was made, 0 when not.
# @table 8009DD88 PuffMakeOn_table
.section .text.PuffMakeOn, "ax", @progbits
.globl PuffMakeOn
PuffMakeOn:
    addiu $sp, $sp, -0x48
    sw $s3, 0x2C($sp)
    lw $s3, 0x58($sp)
    sw $fp, 0x40($sp)
    lbu $fp, 0x63($sp)
    sw $s1, 0x24($sp)
    lbu $s1, 0x67($sp)
    sw $s2, 0x28($sp)
    lbu $s2, 0x6B($sp)
    lhu $t0, 0x6E($sp)
    lui $v0, %hi(sheet_kinds+0xC)
    lw $v0, %lo(sheet_kinds+0xC)($v0)
    sw $s4, 0x30($sp)
    addu $s4, $a0, $zero
    sw $s5, 0x34($sp)
    addu $s5, $a1, $zero
    sw $s6, 0x38($sp)
    addu $s6, $a2, $zero
    sw $s7, 0x3C($sp)
    sh $t0, 0x16($sp)
    lhu $t0, 0x72($sp)
    sll $a2, $a2, 16
    sra $a2, $a2, 13
    sw $ra, 0x44($sp)
    sw $s0, 0x20($sp)
    addu $v0, $v0, $a2
    sh $t0, 0x1E($sp)
    lbu $v0, 0x7($v0)
    beq $s4, $zero, 13f
     addu $s7, $a3, $zero
    andi $v1, $v0, 0xFF
    sltiu $v0, $v1, 0x7
    beq $v0, $zero, 13f
     sll $v0, $v1, 2
    lui $at, %hi(PuffMakeOn_table)
    addu $at, $at, $v0
    lw $v0, %lo(PuffMakeOn_table)($at)
    jr $v0
     nop
1:
    lui $a0, %hi(PuffStillStart)
    addiu $a0, $a0, %lo(PuffStillStart)
    j 11f
     addu $a1, $s1, $zero
2:
    lui $a0, %hi(PuffGrowStart)
    addiu $a0, $a0, %lo(PuffGrowStart)
    addu $a1, $s1, $zero
    addu $a2, $s2, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    addu $a1, $v0, $zero
    beq $a1, $zero, 13f
     li $v1, 0x1
    sw $s4, 0x0($a1)
    sh $s5, 0x4($a1)
    sh $s6, 0x6($a1)
    sh $s7, 0x8($a1)
    sb $fp, 0xA($a1)
    sb $zero, 0xB($a1)
    lw $v0, 0x0($s3)
    sw $v0, 0x10($a1)
    lw $v0, 0x4($s3)
    sw $v0, 0x14($a1)
    lw $t0, 0x5C($sp)
    lw $a0, 0x8($s3)
    sw $t0, 0xC($a1)
    lhu $t0, 0x16($sp)
    sh $t0, 0x1C($a1)
    lhu $t0, 0x1E($sp)
    li $v0, 0x1
    sh $t0, 0x1E($a1)
    sw $v1, 0x6C($a1)
    sw $v1, 0x70($a1)
    j 14f
     sw $a0, 0x18($a1)
3:
    addu $s0, $zero, $zero
4:
    lui $a0, %hi(PuffRingStart)
    addiu $a0, $a0, %lo(PuffRingStart)
    andi $a1, $s1, 0xFF
    andi $a2, $s2, 0xFF
    jal TaskStart
     addu $a3, $zero, $zero
    addu $a0, $v0, $zero
    beql $a0, $zero, 5f
     addiu $s0, $s0, 0x1
    sw $s4, 0x0($a0)
    sh $s5, 0x4($a0)
    sh $s6, 0x6($a0)
    sh $s7, 0x8($a0)
    sb $fp, 0xA($a0)
    sb $zero, 0xB($a0)
    lw $v0, 0x0($s3)
    sw $v0, 0x10($a0)
    lw $v0, 0x4($s3)
    sw $v0, 0x14($a0)
    lw $t0, 0x5C($sp)
    lw $v1, 0x8($s3)
    sw $t0, 0xC($a0)
    lhu $t0, 0x16($sp)
    sh $t0, 0x1C($a0)
    lhu $t0, 0x1E($sp)
    sll $v0, $s0, 11
    sw $v0, 0x6C($a0)
    sw $zero, 0x70($a0)
    sw $v1, 0x18($a0)
    sh $t0, 0x1E($a0)
    addiu $s0, $s0, 0x1
5:
    slti $v0, $s0, 0x4
    bne $v0, $zero, 4b
     li $v0, 0x1
    j 14f
     nop
6:
    lui $a0, %hi(PuffSpinStart)
    addiu $a0, $a0, %lo(PuffSpinStart)
    addu $a1, $s1, $zero
    addu $a2, $s2, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    addu $a0, $v0, $zero
    bnel $a0, $zero, 8f
     sw $s4, 0x0($a0)
7:
    lui $a0, %hi(PuffSinkStart)
    addiu $a0, $a0, %lo(PuffSinkStart)
    addu $a1, $s1, $zero
    addu $a2, $s2, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    addu $a0, $v0, $zero
    beq $a0, $zero, 14f
     addu $v0, $zero, $zero
    sw $s4, 0x0($a0)
8:
    sh $s5, 0x4($a0)
    sh $s6, 0x6($a0)
    sh $s7, 0x8($a0)
    sb $fp, 0xA($a0)
    sb $zero, 0xB($a0)
    lw $v0, 0x0($s3)
    sw $v0, 0x10($a0)
    lw $v0, 0x4($s3)
    sw $v0, 0x14($a0)
    lw $t0, 0x5C($sp)
    lw $v1, 0x8($s3)
    sw $t0, 0xC($a0)
    lhu $t0, 0x16($sp)
    sh $t0, 0x1C($a0)
    lhu $t0, 0x1E($sp)
    li $v0, 0x1
    sh $t0, 0x1E($a0)
    sw $zero, 0x6C($a0)
    j 14f
     sw $v1, 0x18($a0)
9:
    lui $a0, %hi(PuffFadeStart)
    addiu $a0, $a0, %lo(PuffFadeStart)
    addu $a1, $s1, $zero
    addu $a2, $s2, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    addu $a0, $v0, $zero
    bnel $a0, $zero, 12f
     sw $s4, 0x0($a0)
10:
    lui $a0, %hi(PuffSwingStart)
    addiu $a0, $a0, %lo(PuffSwingStart)
    addu $a1, $s1, $zero
11:
    addu $a2, $s2, $zero
    jal TaskStart
     addu $a3, $zero, $zero
    addu $a0, $v0, $zero
    beq $a0, $zero, 14f
     addu $v0, $zero, $zero
    sw $s4, 0x0($a0)
12:
    sh $s5, 0x4($a0)
    sh $s6, 0x6($a0)
    sh $s7, 0x8($a0)
    sb $fp, 0xA($a0)
    sb $zero, 0xB($a0)
    lw $v0, 0x0($s3)
    sw $v0, 0x10($a0)
    lw $v0, 0x4($s3)
    sw $v0, 0x14($a0)
    lw $t0, 0x5C($sp)
    lw $v1, 0x8($s3)
    sw $t0, 0xC($a0)
    lhu $t0, 0x16($sp)
    sh $t0, 0x1C($a0)
    lhu $t0, 0x1E($sp)
    li $v0, 0x1
    sh $t0, 0x1E($a0)
    j 14f
     sw $v1, 0x18($a0)
13:
    addu $v0, $zero, $zero
14:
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
     addiu $sp, $sp, 0x48
.section .rodata.PuffMakeOn_table, "a", @progbits
PuffMakeOn_table:
    .word 1b
    .word 2b
    .word 3b
    .word 6b
    .word 7b
    .word 9b
    .word 10b

# @routine 8000A834 PuffBase
# WHAT IT DOES: Finds what a puff goes with.
# HOW: The figure's first bone when asked for and there, or where the figure stands.
# Entry: the figure, whether it is the bone. Exit: the turn and place.
.section .text.PuffBase, "ax", @progbits
.globl PuffBase
PuffBase:
    sll $a1, $a1, 16
    beq $a1, $zero, 1f
     addiu $v0, $a0, 0x18
    lw $v0, 0x0($a0)
    beql $v0, $zero, 1f
     addiu $v0, $a0, 0x18
1:
    jr $ra
     nop

# @routine 8000A854 PuffStillStart
# WHAT IT DOES: Starts a puff that stays as it is.
# HOW: Loads the sheet and begins its animation.
# Entry: the task's work. Exit: nothing.
.section .text.PuffStillStart, "ax", @progbits
.globl PuffStillStart
PuffStillStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addiu $s0, $s1, 0x20
    addu $a0, $s0, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
    lh $a2, 0x6($s1)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(PuffStillEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PuffStillEnd)
    lui $a0, %hi(PuffStillUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PuffStillUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000A8B8 PuffStillUpdate
# WHAT IT DOES: Shows a still puff until its time is up or its animation has ended.
# HOW: Draws it at its place from the figure.
# Entry: the task's work. Exit: nothing.
.section .text.PuffStillUpdate, "ax", @progbits
.globl PuffStillUpdate
PuffStillUpdate:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s1, 0x34($sp)
    lh $v0, 0x8($s0)
    beq $v0, $zero, 1f
     addiu $s1, $s0, 0x20
    addu $a0, $s1, $zero
    jal SpriteAdvance
     lui $a1, 0x1                         # 0x00010000
    li $v1, 0x2
    bne $v0, $v1, 2f
     nop
1:
    jal TaskEnd
     nop
    j 3f
     nop
2:
    lw $a0, 0x0($s0)
    jal PuffBase
     lh $a1, 0x1E($s0)
    lw $t1, 0x14($v0)
    lw $a2, 0x10($s0)
    lw $t0, 0x18($v0)
    lw $a3, 0x14($s0)
    lw $v0, 0x1C($v0)
    lw $v1, 0x18($s0)
    lh $a1, 0x4($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0xC($s0)
    sw $v0, 0x14($sp)
    lw $v0, 0xC($s0)
    sw $v0, 0x18($sp)
    lh $v0, 0x1C($s0)
    addu $a0, $s1, $zero
    sw $v0, 0x1C($sp)
    lbu $v0, 0xA($s0)
    addu $a2, $t1, $a2
    addu $a3, $t0, $a3
    jal SpriteDraw
     sw $v0, 0x20($sp)
    lh $v0, 0x8($s0)
    blez $v0, 3f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x8($s0)
3:
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8000A988 PuffStillEnd
# WHAT IT DOES: Gives back a still puff's sheet.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.PuffStillEnd, "ax", @progbits
.globl PuffStillEnd
PuffStillEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x20
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000A9A4 PuffGrowStart
# WHAT IT DOES: Starts a puff that grows and shrinks.
# HOW: Loads the sheet and begins its animation.
# Entry: the task's work. Exit: nothing.
.section .text.PuffGrowStart, "ax", @progbits
.globl PuffGrowStart
PuffGrowStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addiu $s0, $s1, 0x20
    addu $a0, $s0, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
    lh $a2, 0x6($s1)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(PuffGrowEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PuffGrowEnd)
    lui $a0, %hi(PuffGrowUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PuffGrowUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000AA08 PuffGrowUpdate
# WHAT IT DOES: Lets a puff spring up, settle, and at its end spring up again and shrink to nothing.
# HOW: The width grows past the size by a half, eases back and waits; when the time is up it grows by two thirds and
#   eases to nothing. A wider picture grows more slowly. The height nears the size by a quarter of what is left in each
#   frame, and at the end grows a little all the time.
# Entry: the task's work. Exit: nothing.
# @table 8009DDA8 PuffGrowUpdate_table
.section .text.PuffGrowUpdate, "ax", @progbits
.globl PuffGrowUpdate
PuffGrowUpdate:
    addiu $sp, $sp, -0x40
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x38($sp)
    sw $s1, 0x34($sp)
    lb $v1, 0xB($s0)
    sltiu $v0, $v1, 0x6
    beq $v0, $zero, 11f
     sll $v0, $v1, 2
    lui $at, %hi(PuffGrowUpdate_table)
    addu $at, $at, $v0
    lw $v0, %lo(PuffGrowUpdate_table)($at)
    jr $v0
     nop
1:
    jal SpriteWidth
     addiu $a0, $s0, 0x20
    addu $v1, $v0, $zero
    slti $v0, $v1, 0x11
    beq $v0, $zero, 2f
     ori $v0, $zero, 0xCCCC
    lw $a0, 0xC($s0)
    sw $v0, 0x78($s0)
    sra $a0, $a0, 8
    sll $v1, $a0, 1
    addu $v1, $v1, $a0
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    j 4f
     subu $v0, $v0, $a0
2:
    slti $v0, $v1, 0x21
    beq $v0, $zero, 3f
     ori $v0, $zero, 0xB333
    lw $v1, 0xC($s0)
    sw $v0, 0x78($s0)
    sra $v1, $v1, 8
    sll $v0, $v1, 3
    addu $v0, $v0, $v1
    sll $v1, $v0, 4
    j 4f
     addu $v0, $v0, $v1
3:
    lw $v1, 0xC($s0)
    ori $v0, $zero, 0x8000
    sw $v0, 0x78($s0)
    sra $v1, $v1, 8
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    sll $v1, $v0, 4
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
4:
    sw $v0, 0x74($s0)
    li $v0, 0x1
    sb $v0, 0xB($s0)
5:
    lw $a0, 0x6C($s0)
    lw $v0, 0x74($s0)
    lw $v1, 0xC($s0)
    addu $a0, $a0, $v0
    sll $v0, $v1, 1
    addu $v0, $v0, $v1
    srl $v1, $v0, 31
    addu $v0, $v0, $v1
    sra $v0, $v0, 1
    sw $a0, 0x6C($s0)
    slt $a0, $v0, $a0
    beq $a0, $zero, 11f
     nop
    sw $v0, 0x6C($s0)
    li $v0, 0x2
    j 11f
     sb $v0, 0xB($s0)
6:
    lw $a1, 0xC($s0)
    lw $a0, 0x6C($s0)
    lw $v1, 0x78($s0)
    subu $v0, $a1, $a0
    sra $v0, $v0, 8
    sra $v1, $v1, 8
    mult $v0, $v1
    mflo $v0
    nop
    nop
    bne $v0, $zero, 10f
     addu $v0, $a0, $v0
    li $v0, 0x3
    sw $a1, 0x6C($s0)
    j 11f
     sb $v0, 0xB($s0)
7:
    lh $v0, 0x8($s0)
    bne $v0, $zero, 12f
     li $v0, 0x4
    j 11f
     sb $v0, 0xB($s0)
8:
    lw $v0, 0xC($s0)
    lui $v1, 0x5555                      # 0x55555556
    ori $v1, $v1, 0x5556
    sll $a0, $v0, 2
    addu $a0, $a0, $v0
    mult $a0, $v1
    lw $v0, 0x6C($s0)
    lw $v1, 0x74($s0)
    sra $a0, $a0, 31
    addu $v0, $v0, $v1
    sw $v0, 0x6C($s0)
    mfhi $t2
    subu $v1, $t2, $a0
    slt $v0, $v1, $v0
    beq $v0, $zero, 11f
     li $v0, 0x5
    sw $v1, 0x6C($s0)
    j 11f
     sb $v0, 0xB($s0)
9:
    lw $a0, 0x6C($s0)
    lw $v1, 0x78($s0)
    subu $v0, $zero, $a0
    sra $v0, $v0, 8
    sra $v1, $v1, 8
    mult $v0, $v1
    mflo $v0
    nop
    nop
    beq $v0, $zero, 17f
     addu $v0, $a0, $v0
10:
    sw $v0, 0x6C($s0)
11:
    lh $v0, 0x8($s0)
    beq $v0, $zero, 15f
     lui $v0, 0x2AAA                      # 0x2AAA0000
12:
    lw $a0, 0xC($s0)
    lw $v0, 0x70($s0)
    subu $v1, $a0, $v0
    bltzl $v1, 13f
     addiu $v1, $v1, 0x3
13:
    sra $v1, $v1, 2
    beq $v1, $zero, 14f
     addu $v0, $v0, $v1
    j 16f
     sw $v0, 0x70($s0)
14:
    j 16f
     sw $a0, 0x70($s0)
15:
    lw $a0, 0xC($s0)
    ori $v0, $v0, 0xAAAB
    mult $a0, $v0
    lw $v1, 0x70($s0)
    sra $a0, $a0, 31
    mfhi $t2
    sra $v0, $t2, 3
    subu $v0, $v0, $a0
    addu $v1, $v1, $v0
    sw $v1, 0x70($s0)
16:
    addiu $s1, $s0, 0x20
    addu $a0, $s1, $zero
    jal SpriteAdvance
     lui $a1, 0x1                         # 0x00010000
    li $v1, 0x2
    bne $v0, $v1, 18f
     nop
17:
    jal TaskEnd
     nop
    j 19f
     nop
18:
    lw $a0, 0x0($s0)
    jal PuffBase
     lh $a1, 0x1E($s0)
    lw $t1, 0x14($v0)
    lw $a2, 0x10($s0)
    lw $t0, 0x18($v0)
    lw $a3, 0x14($s0)
    lw $v0, 0x1C($v0)
    lw $v1, 0x18($s0)
    lh $a1, 0x4($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0x6C($s0)
    sw $v0, 0x14($sp)
    lw $v0, 0x70($s0)
    sw $v0, 0x18($sp)
    lh $v0, 0x1C($s0)
    addu $a0, $s1, $zero
    sw $v0, 0x1C($sp)
    lbu $v0, 0xA($s0)
    addu $a2, $t1, $a2
    addu $a3, $t0, $a3
    jal SpriteDraw
     sw $v0, 0x20($sp)
    lh $v0, 0x8($s0)
    blez $v0, 19f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x8($s0)
19:
    lw $ra, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.PuffGrowUpdate_table, "a", @progbits
PuffGrowUpdate_table:
    .word 1b
    .word 5b
    .word 6b
    .word 7b
    .word 8b
    .word 9b

# @routine 8000AD08 PuffGrowEnd
# WHAT IT DOES: Gives back the sheet of a puff that grew.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.PuffGrowEnd, "ax", @progbits
.globl PuffGrowEnd
PuffGrowEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x20
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000AD24 PuffRingStart
# WHAT IT DOES: Starts one of the four puffs of a ring.
# HOW: Loads the sheet and begins its animation.
# Entry: the task's work. Exit: nothing.
.section .text.PuffRingStart, "ax", @progbits
.globl PuffRingStart
PuffRingStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addiu $s0, $s1, 0x20
    addu $a0, $s0, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
    lh $a2, 0x6($s1)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(PuffRingEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PuffRingEnd)
    lui $a0, %hi(PuffRingUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PuffRingUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000AD88 PuffRingUpdate
# WHAT IT DOES: Moves one of four puffs round in a ring.
# HOW: The ring opens by a quarter of what is left in each frame and closes at the end, when the puffs shrink with it. While it is
#   open they bob up and down three times a round.
# Entry: the task's work. Exit: nothing.
.section .text.PuffRingUpdate, "ax", @progbits
.globl PuffRingUpdate
PuffRingUpdate:
    addiu $sp, $sp, -0x58
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x54($sp)
    sw $fp, 0x50($sp)
    sw $s7, 0x4C($sp)
    sw $s6, 0x48($sp)
    sw $s5, 0x44($sp)
    sw $s4, 0x40($sp)
    sw $s3, 0x3C($sp)
    sw $s2, 0x38($sp)
    sw $s1, 0x34($sp)
    lw $s2, 0xC($s0)
    addiu $a0, $s0, 0x20
    lui $a1, 0x1                         # 0x00010000
    sra $v1, $s2, 8
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 3
    subu $v0, $v0, $v1
    sll $a2, $v0, 6
    subu $s1, $a2, $v0
    sll $v0, $v1, 4
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    jal SpriteAdvance
     addu $s3, $v0, $v1
    li $s4, 0x2
    beq $v0, $s4, 7f
     nop
    lw $a0, 0x0($s0)
    jal PuffBase
     lh $a1, 0x1E($s0)
    lw $t0, 0x14($v0)
    lw $a0, 0x6C($s0)
    lw $a2, 0x18($v0)
    lw $a3, 0x1C($v0)
    lw $v0, 0x10($s0)
    lw $v1, 0x14($s0)
    lw $a1, 0x18($s0)
    addiu $a0, $a0, -0xAA
    andi $a0, $a0, 0x1FFF
    addu $s7, $t0, $v0
    addu $fp, $a2, $v1
    addu $s5, $a3, $a1
    jal Sine
     sw $a0, 0x6C($s0)
    lw $v1, 0x70($s0)
    sll $v0, $v0, 3
    lw $a1, 0x6C($s0)
    sra $v0, $v0, 8
    sra $v1, $v1, 8
    mult $v1, $v0
    mflo $s6
    sll $a0, $a1, 1
    addu $a0, $a0, $a1
    sll $a0, $a0, 16
    jal Sine
     sra $a0, $a0, 16
    lh $a0, 0x6E($s0)
    sra $v1, $s3, 8
    sll $v0, $v0, 3
    sra $v0, $v0, 8
    mult $v1, $v0
    mflo $s3
    jal Cosine
     nop
    lw $a1, 0x70($s0)
    sll $v0, $v0, 3
    sra $v0, $v0, 8
    lb $a0, 0xB($s0)
    li $v1, 0x1
    sra $a2, $a1, 8
    mult $a2, $v0
    mflo $a3
    nop
    nop
    beq $a0, $v1, 5f
     slti $v0, $a0, 0x2
    beq $v0, $zero, 1f
     nop
    beql $a0, $zero, 2f
     subu $v1, $s1, $a1
    j 11f
     nop
1:
    beql $a0, $s4, 6f
     lui $v1, 0x6666                      # 0x66660000
    j 11f
     nop
2:
    bltzl $v1, 3f
     addiu $v1, $v1, 0x3
3:
    sra $v0, $v1, 2
    beq $v0, $zero, 4f
     addu $v0, $a1, $v0
    j 11f
     sw $v0, 0x70($s0)
4:
    li $v0, 0x1
    sw $s1, 0x70($s0)
    j 11f
     sb $v0, 0xB($s0)
5:
    lh $v0, 0x8($s0)
    bne $v0, $zero, 11f
     li $v0, 0x2
    j 11f
     sb $v0, 0xB($s0)
6:
    ori $v1, $v1, 0x6667
    subu $v0, $zero, $s1
    mult $v0, $v1
    addu $s3, $zero, $zero
    sra $v0, $v0, 31
    mfhi $t1
    sra $v1, $t1, 2
    nop
    bgtz $a1, 8f
     subu $v0, $v1, $v0
7:
    jal TaskEnd
     nop
    j 12f
     nop
8:
    lw $v1, 0xC($s0)
    mult $v1, $a2
    mflo $v1
    addu $v0, $a1, $v0
    sw $v0, 0x70($s0)
    sra $v0, $s1, 8
    div $zero, $v1, $v0
    bne $v0, $zero, 9f
     nop
    break 7
9:
    li $at, -0x1
    bne $v0, $at, 10f
     lui $at, 0x8000                      # 0x80000000
    bne $v1, $at, 10f
     nop
    break 6
10:
    mflo $s2
11:
    lh $a1, 0x4($s0)
    addu $v0, $s5, $a3
    sw $v0, 0x10($sp)
    sw $s2, 0x14($sp)
    sw $s2, 0x18($sp)
    lh $v0, 0x1C($s0)
    addiu $a0, $s0, 0x20
    sw $v0, 0x1C($sp)
    lbu $v0, 0xA($s0)
    addu $a2, $s7, $s6
    addu $a3, $fp, $s3
    jal SpriteDraw
     sw $v0, 0x20($sp)
    lh $v0, 0x8($s0)
    blez $v0, 12f
     addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1
    sh $v0, 0x8($s0)
12:
    lw $ra, 0x54($sp)
    lw $fp, 0x50($sp)
    lw $s7, 0x4C($sp)
    lw $s6, 0x48($sp)
    lw $s5, 0x44($sp)
    lw $s4, 0x40($sp)
    lw $s3, 0x3C($sp)
    lw $s2, 0x38($sp)
    lw $s1, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8000B028 PuffRingEnd
# WHAT IT DOES: Gives back the sheet of a puff of a ring.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.PuffRingEnd, "ax", @progbits
.globl PuffRingEnd
PuffRingEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x20
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000B044 PuffSpinStart
# WHAT IT DOES: Starts a puff that spins.
# HOW: Loads the sheet and begins its animation.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSpinStart, "ax", @progbits
.globl PuffSpinStart
PuffSpinStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addiu $s0, $s1, 0x20
    addu $a0, $s0, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
    lh $a2, 0x6($s1)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(PuffSpinEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PuffSpinEnd)
    lui $a0, %hi(PuffSpinUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PuffSpinUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000B0A8 PuffSpinUpdate
# WHAT IT DOES: Lets a puff grow to its full size and shrink away while it spins.
# HOW: It grows by a fixed step and shrinks by 0.3 of what is left. The size and time it was made with are not used.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSpinUpdate, "ax", @progbits
.globl PuffSpinUpdate
PuffSpinUpdate:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    lhu $v0, 0x1C($s0)
    lb $v1, 0xB($s0)
    addiu $v0, $v0, -0x155
    beq $v1, $zero, 1f
     sh $v0, 0x1C($s0)
    li $v0, 0x1
    beq $v1, $v0, 2f
     nop
    j 3f
     nop
1:
    lw $v1, 0x6C($s0)
    lui $v0, 0x1                         # 0x00010000
    addiu $v1, $v1, 0x4CCC
    slt $v0, $v0, $v1
    beq $v0, $zero, 3f
     sw $v1, 0x6C($s0)
    li $v0, 0x1
    j 3f
     sb $v0, 0xB($s0)
2:
    lw $a0, 0x6C($s0)
    subu $v1, $zero, $a0
    sra $v1, $v1, 8
    sll $v0, $v1, 2
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    subu $v0, $v0, $v1
    sll $v0, $v0, 2
    addu $a0, $a0, $v0
    bgtz $a0, 3f
     sw $a0, 0x6C($s0)
    jal TaskEnd
     nop
    j 4f
     nop
3:
    lw $a0, 0x0($s0)
    jal PuffBase
     lh $a1, 0x1E($s0)
    lw $t1, 0x14($v0)
    lw $a2, 0x10($s0)
    lw $t0, 0x18($v0)
    lw $a3, 0x14($s0)
    lw $v0, 0x1C($v0)
    lw $v1, 0x18($s0)
    lh $a1, 0x4($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0x6C($s0)
    sw $v0, 0x14($sp)
    lw $v0, 0x6C($s0)
    sw $v0, 0x18($sp)
    lh $v0, 0x1C($s0)
    addiu $a0, $s0, 0x20
    sw $v0, 0x1C($sp)
    lbu $v0, 0xA($s0)
    addu $a2, $t1, $a2
    addu $a3, $t0, $a3
    jal SpriteDraw
     sw $v0, 0x20($sp)
4:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8000B1B0 PuffSpinEnd
# WHAT IT DOES: Gives back the sheet of a puff that spun.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSpinEnd, "ax", @progbits
.globl PuffSpinEnd
PuffSpinEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x20
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000B1CC PuffSinkStart
# WHAT IT DOES: Starts a puff that sinks.
# HOW: Loads the sheet and begins its animation.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSinkStart, "ax", @progbits
.globl PuffSinkStart
PuffSinkStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x10($sp)
    addiu $s0, $s1, 0x20
    addu $a0, $s0, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
    lh $a2, 0x6($s1)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(PuffSinkEnd)
    jal TaskSetEnd
     addiu $a0, $a0, %lo(PuffSinkEnd)
    lui $a0, %hi(PuffSinkUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PuffSinkUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000B230 PuffSinkUpdate
# WHAT IT DOES: Lets a puff sink a little, stay for its time and shrink away.
# HOW: The size loses a quarter in each frame at the end. The animation is not moved on.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSinkUpdate, "ax", @progbits
.globl PuffSinkUpdate
PuffSinkUpdate:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    lb $v1, 0xB($s0)
    li $v0, 0x1
    beq $v1, $v0, 4f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $v1, $zero, 2f
     lui $v1, 0x6                         # 0x00060000
    j 8f
     nop
1:
    beq $v1, $v0, 6f
     nop
    j 8f
     nop
2:
    lw $v0, 0x6C($s0)
    ori $v1, $v1, 0x6666
    addiu $v0, $v0, -0x51EB
    sw $v0, 0x6C($s0)
    bltzl $v0, 3f
     subu $v0, $zero, $v0
3:
    slt $v1, $v1, $v0
    beq $v1, $zero, 8f
     li $v0, 0x1
    j 8f
     sb $v0, 0xB($s0)
4:
    lh $v0, 0x8($s0)
    bne $v0, $zero, 5f
     addu $v1, $v0, $zero
    li $v0, 0x2
    j 8f
     sb $v0, 0xB($s0)
5:
    addiu $v0, $v1, -0x1
    j 8f
     sh $v0, 0x8($s0)
6:
    lw $v0, 0xC($s0)
    subu $v1, $zero, $v0
    bltzl $v1, 7f
     addiu $v1, $v1, 0x3
7:
    sra $v1, $v1, 2
    addu $v0, $v0, $v1
    bne $v1, $zero, 8f
     sw $v0, 0xC($s0)
    jal TaskEnd
     nop
    j 9f
     nop
8:
    lw $a0, 0x0($s0)
    jal PuffBase
     lh $a1, 0x1E($s0)
    lw $t2, 0x14($v0)
    lw $a2, 0x10($s0)
    lw $a3, 0x18($v0)
    lw $t0, 0x14($s0)
    lw $t1, 0x6C($s0)
    lw $v0, 0x1C($v0)
    lw $v1, 0x18($s0)
    lh $a1, 0x4($s0)
    addu $v0, $v0, $v1
    sw $v0, 0x10($sp)
    lw $v0, 0xC($s0)
    sw $v0, 0x14($sp)
    lw $v0, 0xC($s0)
    sw $v0, 0x18($sp)
    lh $v0, 0x1C($s0)
    addiu $a0, $s0, 0x20
    addu $a3, $a3, $t0
    sw $v0, 0x1C($sp)
    lbu $v0, 0xA($s0)
    addu $a2, $t2, $a2
    addu $a3, $a3, $t1
    jal SpriteDraw
     sw $v0, 0x20($sp)
9:
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8000B370 PuffSinkEnd
# WHAT IT DOES: Gives back the sheet of a puff that sank.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSinkEnd, "ax", @progbits
.globl PuffSinkEnd
PuffSinkEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x20
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000B38C PuffFadeStart
# WHAT IT DOES: Starts a puff that stretches and fades.
# HOW: Loads the sheet, begins its animation; flat, at the figure and fully seen.
# Entry: the task's work. Exit: nothing.
.section .text.PuffFadeStart, "ax", @progbits
.globl PuffFadeStart
PuffFadeStart:
    addiu $sp, $sp, -0x20
    sw $s0, 0x10($sp)
    addu $s0, $a0, $zero
    sw $s1, 0x14($sp)
    addiu $s1, $s0, 0x20
    addu $a0, $s1, $zero
    sw $ra, 0x18($sp)
    jal SpriteOpen
     addu $a1, $zero, $zero
    addu $a0, $s1, $zero
    lh $a2, 0x6($s0)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(PuffFadeEnd)
    addiu $a0, $a0, %lo(PuffFadeEnd)
    li $v0, 0xFF
    sw $zero, 0xC($s0)
    sw $zero, 0x6C($s0)
    jal TaskSetEnd
     sb $v0, 0x70($s0)
    lui $a0, %hi(PuffFadeUpdate)
    jal TaskSetStep
     addiu $a0, $a0, %lo(PuffFadeUpdate)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000B400 PuffFadeUpdate
# WHAT IT DOES: Lets a puff sink and stretch to its full height, and fades it in its last frames.
# HOW: The width is always full. It fades while fewer than eight frames are left.
# Entry: the task's work. Exit: nothing.
.section .text.PuffFadeUpdate, "ax", @progbits
.globl PuffFadeUpdate
PuffFadeUpdate:
    addiu $sp, $sp, -0x30
    sw $s0, 0x28($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x2C($sp)
    lh $v0, 0x8($s0)
    bgez $v0, 1f
     slti $v0, $v0, 0x8
    jal TaskEnd
     nop
    j 4f
     nop
1:
    beq $v0, $zero, 2f
     nop
    lbu $v1, 0x70($s0)
    sltiu $v0, $v1, 0x21
    bne $v0, $zero, 2f
     addiu $v0, $v1, -0x20
    sb $v0, 0x70($s0)
2:
    lhu $v0, 0x8($s0)
    lb $v1, 0xB($s0)
    addiu $v0, $v0, -0x1
    bne $v1, $zero, 3f
     sh $v0, 0x8($s0)
    lw $v0, 0x6C($s0)
    lw $v1, 0xC($s0)
    addiu $v0, $v0, -0x6A7E
    addiu $v1, $v1, 0xCCC
    sw $v0, 0x6C($s0)
    ori $v0, $zero, 0xFFFF
    slt $v0, $v0, $v1
    beq $v0, $zero, 3f
     sw $v1, 0xC($s0)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0xC($s0)
    li $v0, 0x1
    sb $v0, 0xB($s0)
3:
    lw $a0, 0x0($s0)
    jal PuffBase
     lh $a1, 0x1E($s0)
    lw $t2, 0x14($v0)
    lw $a2, 0x10($s0)
    lw $a3, 0x18($v0)
    lw $t0, 0x14($s0)
    lw $t1, 0x6C($s0)
    lw $v1, 0x1C($v0)
    lw $a0, 0x18($s0)
    lh $a1, 0x4($s0)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    addu $v1, $v1, $a0
    sw $v1, 0x10($sp)
    lw $v0, 0xC($s0)
    sw $v0, 0x18($sp)
    lh $v0, 0x1C($s0)
    sw $v0, 0x1C($sp)
    lbu $v0, 0xA($s0)
    addiu $a0, $s0, 0x20
    addu $a3, $a3, $t0
    sw $v0, 0x20($sp)
    lbu $v0, 0x70($s0)
    addu $a2, $t2, $a2
    addu $a3, $a3, $t1
    jal SpriteDrawFaded
     sw $v0, 0x24($sp)
4:
    lw $ra, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x30

# @routine 8000B510 PuffFadeEnd
# WHAT IT DOES: Gives back the sheet of a puff that faded.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.PuffFadeEnd, "ax", @progbits
.globl PuffFadeEnd
PuffFadeEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x20
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18

# @routine 8000B52C PuffSwingStart
# WHAT IT DOES: Starts a puff that swings up and down.
# HOW: Loads the sheet and begins its animation.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSwingStart, "ax", @progbits
.globl PuffSwingStart
PuffSwingStart:
    addiu $sp, $sp, -0x20
    sw $s1, 0x14($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(PuffSwingEnd)
    addiu $a0, $a0, %lo(PuffSwingEnd)
    sw $ra, 0x18($sp)
    jal TaskSetEnd
     sw $s0, 0x10($sp)
    addiu $s0, $s1, 0x20
    addu $a0, $s0, $zero
    jal SpriteOpen
     addu $a1, $zero, $zero
    addu $a0, $s0, $zero
    lh $a2, 0x6($s1)
    lui $a1, 0x1                         # 0x00010000
    jal SpritePlay
     li $a3, -0x1
    lui $a0, %hi(PuffSwingUpdate)
    addiu $a0, $a0, %lo(PuffSwingUpdate)
    sw $zero, 0x6C($s1)
    jal TaskSetStep
     sh $zero, 0x70($s1)
    lw $ra, 0x18($sp)
    lw $s1, 0x14($sp)
    lw $s0, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x20

# @routine 8000B598 PuffSwingUpdate
# WHAT IT DOES: Swings a puff up and down for its time.
# HOW: The height is the sine of an angle that goes on in each frame.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSwingUpdate, "ax", @progbits
.globl PuffSwingUpdate
PuffSwingUpdate:
    addiu $sp, $sp, -0x38
    sw $s0, 0x30($sp)
    addu $s0, $a0, $zero
    sw $ra, 0x34($sp)
    lh $v0, 0x8($s0)
    bgez $v0, 1f
     addu $v1, $v0, $zero
    jal TaskEnd
     nop
    j 2f
     nop
1:
    lh $a0, 0x70($s0)
    addiu $v0, $v1, -0x1
    jal Sine
     sh $v0, 0x8($s0)
    lw $a0, 0x0($s0)
    lh $a1, 0x1E($s0)
    sll $v0, $v0, 3
    sra $v0, $v0, 8
    sll $v1, $v0, 2
    addu $v1, $v1, $v0
    sll $v1, $v1, 3
    addu $v1, $v1, $v0
    lhu $a2, 0x70($s0)
    sll $v1, $v1, 4
    subu $v1, $v1, $v0
    sw $v1, 0x6C($s0)
    addiu $a2, $a2, 0x111
    jal PuffBase
     sh $a2, 0x70($s0)
    lw $t2, 0x14($v0)
    lw $a2, 0x10($s0)
    lw $a3, 0x18($v0)
    lw $t0, 0x14($s0)
    lw $t1, 0x6C($s0)
    lw $v1, 0x1C($v0)
    lw $a0, 0x18($s0)
    lh $a1, 0x4($s0)
    lui $v0, 0x1                         # 0x00010000
    sw $v0, 0x14($sp)
    addu $v1, $v1, $a0
    sw $v1, 0x10($sp)
    lw $v0, 0xC($s0)
    addiu $a0, $s0, 0x20
    sw $v0, 0x18($sp)
    lh $v0, 0x1C($s0)
    addu $a3, $a3, $t0
    addu $a2, $t2, $a2
    sw $v0, 0x1C($sp)
    lbu $v1, 0xA($s0)
    addu $a3, $a3, $t1
    li $v0, 0xFF
    sw $v0, 0x24($sp)
    jal SpriteDrawFaded
     sw $v1, 0x20($sp)
2:
    lw $ra, 0x34($sp)
    lw $s0, 0x30($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8000B684 PuffSwingEnd
# WHAT IT DOES: Gives back the sheet of a puff that swung.
# HOW: Hands the sprite on.
# Entry: the task's work. Exit: nothing.
.section .text.PuffSwingEnd, "ax", @progbits
.globl PuffSwingEnd
PuffSwingEnd:
    addiu $sp, $sp, -0x18
    sw $ra, 0x10($sp)
    jal SpriteClose
     addiu $a0, $a0, 0x20
    lw $ra, 0x10($sp)
    jr $ra
     addiu $sp, $sp, 0x18
