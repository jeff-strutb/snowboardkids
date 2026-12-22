# The riders' figures outside a race: a figure is a rider's fourteen parts
# hung on one another, moved by the motions of one shared file. Each stands in
# a memory block of its own and is known by its index, 0 to 5.

.set noreorder
.set noat
.set nomacro

# @routine 80041CC0 FigureLoadMotions
# WHAT IT DOES: Loads one file of motions for the figures.
# HOW: Unpacks ROM 0x5E34A0 into the block the motions are read from.
# Entry: nothing. Exit: nothing.
.section .text.FigureLoadMotions, "ax", @progbits
.globl FigureLoadMotions
FigureLoadMotions:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, 0x5E                        # 0x005E0000
    lui $a1, 0x61                        # 0x00610000
    addiu $a1, $a1, -0x7AA0
    addiu $a0, $a0, 0x34A0
    jal FileLoadPacked
     li $a2, 0x3F
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80041CF0 FigureLoadOtherMotions
# WHAT IT DOES: Loads the other file of motions for the figures.
# HOW: Unpacks ROM 0x215BE0 into the block the motions are read from.
# Entry: nothing. Exit: nothing.
.section .text.FigureLoadOtherMotions, "ax", @progbits
.globl FigureLoadOtherMotions
FigureLoadOtherMotions:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    lui $a0, 0x21                        # 0x00210000
    lui $a1, 0x22                        # 0x00220000
    addiu $a1, $a1, -0x2630
    addiu $a0, $a0, 0x5BE0
    jal FileLoadPacked
     li $a2, 0x3F
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80041D20 FigureInit
# WHAT IT DOES: Makes a figure of a rider.
# HOW: Loads the rider's model and pictures, takes a block for the figure and puts
#   it into the standing pose.
# Entry: index, which figure; rider, who it is. Exit: nothing.
.section .text.FigureInit, "ax", @progbits
.globl FigureInit
FigureInit:
    addiu $sp, $sp, -0x20
    move $t6, $a1
    lui $t8, %hi(rider_model_rom_files)
    addiu $t8, $t8, %lo(rider_model_rom_files)
    sll $v1, $t6, 3
    sw $a0, 0x20($sp)
    addu $v0, $v1, $t8
    lw $a2, 0x20($sp)
    sw $a1, 0x24($sp)
    sw $ra, 0x14($sp)
    lw $a1, 0x4($v0)
    lw $a0, 0x0($v0)
    sw $v1, 0x18($sp)
    jal FileLoad
     addiu $a2, $a2, 0x33
    lw $v1, 0x18($sp)
    lui $t9, %hi(rider_picture_rom_files)
    addiu $t9, $t9, %lo(rider_picture_rom_files)
    addu $v0, $v1, $t9
    lw $a2, 0x20($sp)
    lw $a0, 0x0($v0)
    lw $a1, 0x4($v0)
    jal FileLoadPacked
     addiu $a2, $a2, 0x39
    jal MemoryTake
     li $a0, 0x308
    lw $t0, 0x20($sp)
    lui $t2, %hi(loaded_blocks)
    addiu $t2, $t2, %lo(loaded_blocks)
    sll $t1, $t0, 1
    addu $v1, $t1, $t2
    sh $v0, 0x5A($v1)
    lh $a0, 0x5A($v1)
    jal MemoryAddress
     nop
    lw $t3, 0x20($sp)
    move $a0, $v0
    sh $t3, 0x0($v0)
    lw $t4, 0x24($sp)
    jal FigureAssemble
     sh $t4, 0x2($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80041DD4 FigureStartMotion
# WHAT IT DOES: Starts a motion on a figure.
# HOW: The motion file begins with a table of where each motion lies, counted in
#   halfwords. A motion begins with its number of frames; one is added to the
#   frames left for the step that comes before the first frame is taken.
# Entry: index, which figure; motion, its number. Exit: nothing.
.section .text.FigureStartMotion, "ax", @progbits
.globl FigureStartMotion
FigureStartMotion:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    lui $a0, %hi(loaded_blocks+0x7E)
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x7E)($a0)
    jal MemoryAddress
     sw $a1, 0x24($sp)
    lw $t6, 0x24($sp)
    lw $t1, 0x20($sp)
    sll $t7, $t6, 2
    addu $t8, $v0, $t7
    lw $t9, 0x0($t8)
    lui $a0, %hi(loaded_blocks+0x5A)
    sll $t2, $t1, 1
    addu $a0, $a0, $t2
    sll $t0, $t9, 1
    addu $v1, $t0, $v0
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    jal MemoryAddress
     sw $v1, 0x18($sp)
    lw $v1, 0x18($sp)
    nop
    lh $a0, 0x0($v1)
    addiu $v1, $v1, 0x2
    sh $a0, 0x14($v0)
    lh $t3, 0x14($v0)
    sw $v1, 0xC($v0)
    addiu $t4, $t3, 0x1
    sh $t4, 0x14($v0)
    sw $v1, 0x10($v0)
    sh $a0, 0x16($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80041E60 FigureFind
# WHAT IT DOES: Finds a figure's record.
# HOW: The address of its memory block.
# Entry: index, which figure. Exit: the figure.
.section .text.FigureFind, "ax", @progbits
.globl FigureFind
FigureFind:
    sll $t6, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addiu $sp, $sp, -0x18
    addu $a0, $a0, $t6
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    jal MemoryAddress
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 80041E90 FigureNextFrame
# WHAT IT DOES: Takes the next frame of a figure's motion.
# HOW: A frame is the fourteen parts' places, then their fourteen turns, three
#   halfwords each; the places are kept 2048 times as large.
# Entry: the figure. Exit: nothing.
.section .text.FigureNextFrame, "ax", @progbits
.globl FigureNextFrame
FigureNextFrame:
    lw $v0, 0x10($a0)
    move $v1, $zero
    move $a1, $a0
1:
    lh $t6, 0x0($v0)
    addiu $v1, $v1, 0x1
    sll $t7, $t6, 11
    sw $t7, 0x24($a1)
    lh $t8, 0x2($v0)
    slti $at, $v1, 0xE
    sll $t9, $t8, 11
    sw $t9, 0x28($a1)
    lh $t0, 0x4($v0)
    addiu $a1, $a1, 0x14
    sll $t1, $t0, 11
    sw $t1, 0x18($a1)
    bne $at, $zero, 1b
     addiu $v0, $v0, 0x6
    lh $t2, 0x0($v0)
    addiu $v0, $v0, 0xC
    sh $t2, 0x1E($a0)
    lh $t3, -0xA($v0)
    li $v1, 0x2
    sh $t3, 0x20($a0)
    lh $t4, -0x8($v0)
    addiu $a1, $a0, 0x28
    sh $t4, 0x22($a0)
    lh $t5, -0x6($v0)
    li $a2, 0xE
    sh $t5, 0x32($a0)
    lh $t6, -0x4($v0)
    nop
    sh $t6, 0x34($a0)
    lh $t7, -0x2($v0)
    nop
    sh $t7, 0x36($a0)
2:
    lh $t8, 0x0($v0)
    addiu $v1, $v1, 0x4
    sh $t8, 0x1E($a1)
    lh $t9, 0x2($v0)
    addiu $v0, $v0, 0x18
    sh $t9, 0x20($a1)
    lh $t0, -0x14($v0)
    addiu $a1, $a1, 0x50
    sh $t0, -0x2E($a1)
    lh $t1, -0x12($v0)
    nop
    sh $t1, -0x1E($a1)
    lh $t2, -0x10($v0)
    nop
    sh $t2, -0x1C($a1)
    lh $t3, -0xE($v0)
    nop
    sh $t3, -0x1A($a1)
    lh $t4, -0xC($v0)
    nop
    sh $t4, -0xA($a1)
    lh $t5, -0xA($v0)
    nop
    sh $t5, -0x8($a1)
    lh $t6, -0x8($v0)
    nop
    sh $t6, -0x6($a1)
    lh $t7, -0x6($v0)
    nop
    sh $t7, 0xA($a1)
    lh $t8, -0x4($v0)
    nop
    sh $t8, 0xC($a1)
    lh $t9, -0x2($v0)
    bne $v1, $a2, 2b
     sh $t9, 0xE($a1)
    jr $ra
     sw $v0, 0x10($a0)

# @routine 80041FB4 FigurePlayOnce
# WHAT IT DOES: Moves a figure one frame on and stops at the motion's end.
# HOW: With one frame left nothing moves any more; otherwise takes the next.
# Entry: index, which figure. Exit: 1 when the motion is at its end, or 0.
.section .text.FigurePlayOnce, "ax", @progbits
.globl FigurePlayOnce
FigurePlayOnce:
    sll $t6, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addiu $sp, $sp, -0x28
    addu $a0, $a0, $t6
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    jal MemoryAddress
     nop
    lh $t7, 0x14($v0)
    li $at, 0x1
    beq $t7, $at, 1f
     move $a0, $v0
    lh $t8, 0x14($v0)
    nop
    addiu $t9, $t8, -0x1
    sh $t9, 0x14($v0)
    jal FigureNextFrame
     sw $v0, 0x1C($sp)
    lw $a0, 0x1C($sp)
    li $at, 0x1
    lh $t0, 0x14($a0)
    move $v0, $zero
    bne $t0, $at, 2f
     nop
    b 2f
     li $v0, 0x1
1:
    b 2f
     li $v0, 0x1
2:
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x28
    jr $ra
     nop

# @routine 80042034 FigurePlayLoop
# WHAT IT DOES: Moves a figure one frame on and begins the motion again at its end.
# HOW: When no frame is left goes back to the first, then takes the next frame.
# Entry: index, which figure. Exit: nothing.
.section .text.FigurePlayLoop, "ax", @progbits
.globl FigurePlayLoop
FigurePlayLoop:
    sll $t6, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addiu $sp, $sp, -0x18
    addu $a0, $a0, $t6
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    jal MemoryAddress
     nop
    lh $t7, 0x14($v0)
    move $a0, $v0
    addiu $t8, $t7, -0x1
    sh $t8, 0x14($v0)
    lh $t9, 0x14($v0)
    nop
    bgtz $t9, 1f
     nop
    lh $t0, 0x16($v0)
    lw $t1, 0xC($v0)
    sh $t0, 0x14($v0)
    sw $t1, 0x10($v0)
1:
    jal FigureNextFrame
     nop
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004209C FigurePlace
# WHAT IT DOES: Puts a figure at a place.
# HOW: Stores the three coordinates.
# Entry: index, which figure; the place. Exit: nothing.
.section .text.FigurePlace, "ax", @progbits
.globl FigurePlace
FigurePlace:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sll $t7, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addu $a0, $a0, $t7
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    jal MemoryAddress
     sw $a3, 0x24($sp)
    lw $t8, 0x1C($sp)
    nop
    sw $t8, 0x134($v0)
    lw $t9, 0x20($sp)
    nop
    sw $t9, 0x138($v0)
    lw $t0, 0x24($sp)
    nop
    sw $t0, 0x13C($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 800420FC FigureTurn
# WHAT IT DOES: Turns a figure.
# HOW: Stores the three angles.
# Entry: index, which figure; the angles, 4096 to a turn. Exit: nothing.
.section .text.FigureTurn, "ax", @progbits
.globl FigureTurn
FigureTurn:
    addiu $sp, $sp, -0x18
    sw $a0, 0x18($sp)
    sll $t7, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addu $a0, $a0, $t7
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    sw $a1, 0x1C($sp)
    sw $a2, 0x20($sp)
    jal MemoryAddress
     sw $a3, 0x24($sp)
    lh $t8, 0x1E($sp)
    nop
    sh $t8, 0x140($v0)
    lh $t9, 0x22($sp)
    nop
    sh $t9, 0x142($v0)
    lh $t0, 0x26($sp)
    nop
    sh $t0, 0x144($v0)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004215C FigurePose
# WHAT IT DOES: Works out where each part of a figure is drawn.
# HOW: Makes a matrix from each part's three angles and one from the figure's,
#   multiplies each part's by the figure's, and turns each part's place by the
#   figure's matrix before adding the figure's place. All in 4.12 fixed point.
# Entry: the figure. Exit: its place records are set.
.section .text.FigurePose, "ax", @progbits
.globl FigurePose
FigurePose:
    addiu $sp, $sp, -0x280
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s2, 0x20($sp)
    sw $s0, 0x18($sp)
    move $s7, $a0
    sw $ra, 0x3C($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s1, 0x1C($sp)
    addiu $s0, $sp, 0xA0
    move $s2, $a0
    addiu $fp, $sp, 0x260
1:
    lh $a0, 0x1E($s2)
    jal Sine
     nop
    lh $a0, 0x1E($s2)
    jal Cosine
     move $s5, $v0
    lh $a0, 0x20($s2)
    jal Sine
     move $s6, $v0
    lh $a0, 0x20($s2)
    jal Cosine
     move $s4, $v0
    lh $a0, 0x22($s2)
    jal Sine
     move $s3, $v0
    lh $a0, 0x22($s2)
    jal Cosine
     move $s1, $v0
    multu $s3, $v0
    subu $t4, $zero, $s4
    sh $t4, 0x4($s0)
    addiu $s0, $s0, 0x20
    addiu $s2, $s2, 0x14
    mflo $t6
    bgez $t6, 2f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
2:
    multu $s3, $s1
    sh $t7, -0x20($s0)
    mflo $t8
    bgez $t8, 3f
     sra $t9, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t9, $at, 12
3:
    multu $s5, $s4
    subu $t8, $zero, $s1
    sh $t9, -0x1E($s0)
    mflo $a0
    bgez $a0, 4f
     sra $t5, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t5, $at, 12
4:
    multu $t5, $v0
    move $a0, $t5
    mflo $t6
    bgez $t6, 5f
     sra $t7, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t7, $at, 12
5:
    multu $s6, $t8
    mflo $t9
    bgez $t9, 6f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
6:
    multu $a0, $s1
    addu $t5, $t7, $t4
    sh $t5, -0x1A($s0)
    mflo $t6
    bgez $t6, 7f
     sra $t8, $t6, 12
    addiu $at, $t6, 0xFFF
    sra $t8, $at, 12
7:
    multu $s6, $v0
    mflo $t9
    bgez $t9, 8f
     sra $t7, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t7, $at, 12
8:
    multu $s5, $s3
    addu $t4, $t8, $t7
    sh $t4, -0x18($s0)
    mflo $t5
    bgez $t5, 9f
     sra $t6, $t5, 12
    addiu $at, $t5, 0xFFF
    sra $t6, $at, 12
9:
    multu $s6, $s4
    sh $t6, -0x16($s0)
    mflo $a0
    bgez $a0, 10f
     sra $t9, $a0, 12
    addiu $at, $a0, 0xFFF
    sra $t9, $at, 12
10:
    multu $t9, $v0
    move $a0, $t9
    mflo $t8
    bgez $t8, 11f
     sra $t7, $t8, 12
    addiu $at, $t8, 0xFFF
    sra $t7, $at, 12
11:
    multu $s5, $s1
    mflo $t4
    bgez $t4, 12f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
12:
    multu $a0, $s1
    subu $t4, $zero, $s5
    addu $t6, $t7, $t5
    sh $t6, -0x14($s0)
    mflo $t9
    bgez $t9, 13f
     sra $t8, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t8, $at, 12
13:
    multu $t4, $v0
    mflo $t7
    bgez $t7, 14f
     sra $t5, $t7, 12
    addiu $at, $t7, 0xFFF
    sra $t5, $at, 12
14:
    multu $s6, $s3
    addu $t6, $t8, $t5
    sh $t6, -0x12($s0)
    mflo $t9
    bgez $t9, 15f
     sra $t4, $t9, 12
    addiu $at, $t9, 0xFFF
    sra $t4, $at, 12
15:
    bne $s0, $fp, 1b
     sh $t4, -0x10($s0)
    lh $a1, 0x140($s7)
    lh $a2, 0x142($s7)
    lh $a3, 0x144($s7)
    jal TurnZXY
     addiu $a0, $sp, 0x260
    lw $t7, 0x134($s7)
    move $s5, $s7
    sw $t7, 0x274($sp)
    lw $t8, 0x138($s7)
    addiu $t2, $sp, 0xA0
    sw $t8, 0x278($sp)
    lw $t5, 0x13C($s7)
    addiu $t3, $sp, 0x260
    li $t1, 0x12
    addiu $a1, $sp, 0x266
    sw $t5, 0x27C($sp)
16:
    move $a2, $s5
    move $a3, $zero
    move $v1, $t2
17:
    move $a0, $a2
    addiu $v0, $sp, 0x260
18:
    lh $t6, 0xC($v0)
    lh $t9, 0x4($v1)
    lh $t7, 0x0($v1)
    multu $t6, $t9
    lh $t8, 0x0($v0)
    lh $t9, 0x2($v1)
    addiu $v0, $v0, 0x2
    addiu $a0, $a0, 0x2
    mflo $t4
    nop
    nop
    multu $t7, $t8
    lh $t7, 0x4($v0)
    mflo $t5
    addu $t6, $t4, $t5
    nop
    multu $t9, $t7
    mflo $t8
    addu $t4, $t6, $t8
    bgez $t4, 19f
     sra $t5, $t4, 12
    addiu $at, $t4, 0xFFF
    sra $t5, $at, 12
19:
    bne $v0, $a1, 18b
     sh $t5, 0x146($a0)
    addiu $a3, $a3, 0x6
    addiu $a2, $a2, 0x6
    bne $a3, $t1, 17b
     addiu $v1, $v1, 0x6
    addiu $t2, $t2, 0x20
    sltu $at, $t2, $t3
    bne $at, $zero, 16b
     addiu $s5, $s5, 0x20
    move $s5, $s7
    move $s3, $s7
    li $s7, 0x118
    move $s6, $zero
    addiu $s4, $sp, 0x26C
20:
    addiu $s2, $sp, 0x260
    move $s0, $s2
    move $s1, $s5
21:
    lh $a1, 0x6($s0)
    lw $a3, 0x28($s3)
    sra $a0, $a1, 31
    jal __ll_mul
     sra $a2, $a3, 31
    sw $v0, 0x60($sp)
    sw $v1, 0x64($sp)
    lw $a3, 0x24($s3)
    lh $a1, 0x0($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    sw $v0, 0x68($sp)
    sw $v1, 0x6C($sp)
    lw $a3, 0x2C($s3)
    lh $a1, 0xC($s0)
    sra $a2, $a3, 31
    jal __ll_mul
     sra $a0, $a1, 31
    lw $t7, 0x6C($sp)
    lw $t5, 0x64($sp)
    addu $t9, $v1, $t7
    sltu $at, $t9, $t7
    lw $t6, 0x68($sp)
    addu $t8, $at, $v0
    addu $a1, $t9, $t5
    lw $t4, 0x60($sp)
    sltu $at, $a1, $t5
    addu $t8, $t8, $t6
    addu $a0, $at, $t8
    li $a2, 0x0
    li $a3, 0x1000
    jal __ll_div
     addu $a0, $a0, $t4
    sw $v1, 0x15C($s1)
    lw $t6, 0x14($s2)
    addiu $s2, $s2, 0x4
    addu $t7, $v1, $t6
    addiu $s0, $s0, 0x2
    addiu $s1, $s1, 0x4
    bne $s2, $s4, 21b
     sw $t7, 0x158($s1)
    addiu $s6, $s6, 0x14
    addiu $s5, $s5, 0x20
    bne $s6, $s7, 20b
     addiu $s3, $s3, 0x14
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x280

# @routine 80042564 FigureUnusedFirst
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.FigureUnusedFirst, "ax", @progbits
.globl FigureUnusedFirst
FigureUnusedFirst:
    jr $ra
     nop

# @routine 8004256C FigureUnusedSecond
# WHAT IT DOES: Nothing. Nothing is known to reach it.
# HOW: Returns.
# Entry: nothing. Exit: nothing.
.section .text.FigureUnusedSecond, "ax", @progbits
.globl FigureUnusedSecond
FigureUnusedSecond:
    jr $ra
     nop

# @routine 80042574 FigureDraw
# WHAT IT DOES: Draws a figure, from the list of things to draw.
# HOW: Only in the figure's own view. Points segment 2 at the model and 3 at the
#   pictures, then draws parts 1 to 13, each under its own matrix; part 0 is
#   the board and stays out. A part is left out when no matrix is to be had.
# Entry: the figure. Exit: gfx_next is moved past the commands.
.section .text.FigureDraw, "ax", @progbits
.globl FigureDraw
FigureDraw:
    addiu $sp, $sp, -0x40
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    lhu $t7, 0x8($a0)
    move $s3, $a0
    bne $t6, $t7, 3f
     lui $s1, %hi(loaded_blocks)
    lui $s2, %hi(gfx_next)
    addiu $s2, $s2, %lo(gfx_next)
    lw $v1, 0x0($s2)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s2)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $s0, 0x0($s2)
    lui $t1, 0xBC00                      # 0xBC000806
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s2)
    ori $t1, $t1, 0x806
    sw $t1, 0x0($s0)
    lhu $t2, 0x0($a0)
    addiu $s1, $s1, %lo(loaded_blocks)
    sll $t3, $t2, 1
    addu $t4, $s1, $t3
    lh $a0, 0x66($t4)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s0)
    lw $s4, 0x0($s2)
    lui $t6, 0xBC00                      # 0xBC000C06
    addiu $t5, $s4, 0x8
    sw $t5, 0x0($s2)
    ori $t6, $t6, 0xC06
    sw $t6, 0x0($s4)
    lhu $t7, 0x0($s3)
    nop
    sll $t8, $t7, 1
    addu $t9, $s1, $t8
    lh $a0, 0x72($t9)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s4)
    lui $s4, 0x102                       # 0x01020040
    lui $s6, %hi(figure_part_lists)
    addiu $s6, $s6, %lo(figure_part_lists)
    ori $s4, $s4, 0x40
    li $s0, 0x1
    addiu $s1, $s3, 0x168
    li $fp, 0xE
    li $s7, 0xD
    lui $s5, 0x600                       # 0x06000000
1:
    jal MatrixMake
     move $a0, $s1
    beq $v0, $zero, 2f
     nop
    lw $v1, 0x0($s2)
    sll $t6, $s0, 2
    addiu $t0, $v1, 0x8
    sw $t0, 0x0($s2)
    sw $v0, 0x4($v1)
    sw $s4, 0x0($v1)
    lw $v1, 0x0($s2)
    nop
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($s2)
    sw $s5, 0x0($v1)
    lhu $t2, 0x2($s3)
    nop
    multu $t2, $s7
    mflo $t3
    sll $t4, $t3, 2
    addu $t5, $s6, $t4
    addu $t7, $t5, $t6
    lw $t8, -0x4($t7)
    nop
    sw $t8, 0x4($v1)
2:
    addiu $s0, $s0, 0x1
    bne $s0, $fp, 1b
     addiu $s1, $s1, 0x20
3:
    lw $ra, 0x3C($sp)
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 8004270C FigureDrawOnBoard
# WHAT IT DOES: Draws a figure on its board.
# HOW: Under part 0's matrix BoardDraw draws the board; the rest is as in
#   FigureDraw.
# Entry: the figure. Exit: gfx_next is moved past the commands.
.section .text.FigureDrawOnBoard, "ax", @progbits
.globl FigureDrawOnBoard
FigureDrawOnBoard:
    addiu $sp, $sp, -0x40
    sw $ra, 0x3C($sp)
    sw $fp, 0x38($sp)
    sw $s7, 0x34($sp)
    sw $s6, 0x30($sp)
    sw $s5, 0x2C($sp)
    sw $s4, 0x28($sp)
    sw $s3, 0x24($sp)
    sw $s2, 0x20($sp)
    sw $s1, 0x1C($sp)
    sw $s0, 0x18($sp)
    lui $t6, %hi(view_number)
    lbu $t6, %lo(view_number)($t6)
    lhu $t7, 0x8($a0)
    move $s3, $a0
    bne $t6, $t7, 4f
     lw $ra, 0x3C($sp)
    jal MatrixMake
     addiu $a0, $a0, 0x148
    beq $v0, $zero, 1f
     move $a0, $v0
    lh $a1, 0x4($s3)
    lh $a2, 0x6($s3)
    jal BoardDraw
     nop
1:
    lui $s2, %hi(gfx_next)
    addiu $s2, $s2, %lo(gfx_next)
    lw $v1, 0x0($s2)
    lui $t9, 0xE700                      # 0xE7000000
    addiu $t8, $v1, 0x8
    sw $t8, 0x0($s2)
    sw $zero, 0x4($v1)
    sw $t9, 0x0($v1)
    lw $s0, 0x0($s2)
    lui $t1, 0xBC00                      # 0xBC000806
    addiu $t0, $s0, 0x8
    sw $t0, 0x0($s2)
    ori $t1, $t1, 0x806
    sw $t1, 0x0($s0)
    lhu $t2, 0x0($s3)
    lui $s1, %hi(loaded_blocks)
    addiu $s1, $s1, %lo(loaded_blocks)
    sll $t3, $t2, 1
    addu $t4, $s1, $t3
    lh $a0, 0x66($t4)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s0)
    lw $s4, 0x0($s2)
    lui $t6, 0xBC00                      # 0xBC000C06
    addiu $t5, $s4, 0x8
    sw $t5, 0x0($s2)
    ori $t6, $t6, 0xC06
    sw $t6, 0x0($s4)
    lhu $t7, 0x0($s3)
    nop
    sll $t8, $t7, 1
    addu $t9, $s1, $t8
    lh $a0, 0x72($t9)
    jal MemoryAddress
     nop
    sw $v0, 0x4($s4)
    lui $s4, 0x102                       # 0x01020040
    lui $s6, %hi(figure_part_lists)
    addiu $s6, $s6, %lo(figure_part_lists)
    ori $s4, $s4, 0x40
    li $s0, 0x1
    addiu $s1, $s3, 0x168
    li $fp, 0xE
    li $s7, 0xD
    lui $s5, 0x600                       # 0x06000000
2:
    jal MatrixMake
     move $a0, $s1
    beq $v0, $zero, 3f
     nop
    lw $v1, 0x0($s2)
    sll $t6, $s0, 2
    addiu $t0, $v1, 0x8
    sw $t0, 0x0($s2)
    sw $v0, 0x4($v1)
    sw $s4, 0x0($v1)
    lw $v1, 0x0($s2)
    nop
    addiu $t1, $v1, 0x8
    sw $t1, 0x0($s2)
    sw $s5, 0x0($v1)
    lhu $t2, 0x2($s3)
    nop
    multu $t2, $s7
    mflo $t3
    sll $t4, $t3, 2
    addu $t5, $s6, $t4
    addu $t7, $t5, $t6
    lw $t8, -0x4($t7)
    nop
    sw $t8, 0x4($v1)
3:
    addiu $s0, $s0, 0x1
    bne $s0, $fp, 2b
     addiu $s1, $s1, 0x20
    lw $ra, 0x3C($sp)
4:
    lw $s0, 0x18($sp)
    lw $s1, 0x1C($sp)
    lw $s2, 0x20($sp)
    lw $s3, 0x24($sp)
    lw $s4, 0x28($sp)
    lw $s5, 0x2C($sp)
    lw $s6, 0x30($sp)
    lw $s7, 0x34($sp)
    lw $fp, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800428C8 FigureShow
# WHAT IT DOES: Has a figure drawn this frame, in view 0.
# HOW: Places its parts and puts FigureDraw on the list scene_draw_list_2.
# Entry: index, which figure. Exit: nothing.
.section .text.FigureShow, "ax", @progbits
.globl FigureShow
FigureShow:
    sll $t6, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addiu $sp, $sp, -0x20
    addu $a0, $a0, $t6
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    jal FigurePose
     sw $v0, 0x1C($sp)
    lw $a2, 0x1C($sp)
    lui $a0, %hi(scene_draw_list_2)
    lui $a1, %hi(FigureDraw)
    addiu $a1, $a1, %lo(FigureDraw)
    addiu $a0, $a0, %lo(scene_draw_list_2)
    jal DrawQueueAdd
     sh $zero, 0x8($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80042920 FigureShowOnBoard
# WHAT IT DOES: Has a figure drawn this frame on a board, in view 0.
# HOW: As FigureShow, but by FigureDrawOnBoard.
# Entry: index, which figure; the board; its design. Exit: nothing.
.section .text.FigureShowOnBoard, "ax", @progbits
.globl FigureShowOnBoard
FigureShowOnBoard:
    sll $t6, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addiu $sp, $sp, -0x20
    addu $a0, $a0, $t6
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    sw $a1, 0x24($sp)
    jal MemoryAddress
     sw $a2, 0x28($sp)
    move $a0, $v0
    jal FigurePose
     sw $v0, 0x1C($sp)
    lw $a2, 0x1C($sp)
    lui $a0, %hi(scene_draw_list_2)
    sh $zero, 0x8($a2)
    lw $t7, 0x24($sp)
    lui $a1, %hi(FigureDrawOnBoard)
    sh $t7, 0x4($a2)
    lw $t8, 0x28($sp)
    addiu $a1, $a1, %lo(FigureDrawOnBoard)
    addiu $a0, $a0, %lo(scene_draw_list_2)
    jal DrawQueueAdd
     sh $t8, 0x6($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 8004298C FigureShowOnBoardAgain
# WHAT IT DOES: The same as FigureShowOnBoard with one parameter more.
# HOW: The last parameter is never read.
# Entry: index, which figure; the board; its design; one unused. Exit: nothing.
.section .text.FigureShowOnBoardAgain, "ax", @progbits
.globl FigureShowOnBoardAgain
FigureShowOnBoardAgain:
    addiu $sp, $sp, -0x20
    sw $a0, 0x20($sp)
    sll $t6, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addu $a0, $a0, $t6
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    sw $a1, 0x24($sp)
    sw $a2, 0x28($sp)
    jal MemoryAddress
     sw $a3, 0x2C($sp)
    move $a0, $v0
    jal FigurePose
     sw $v0, 0x1C($sp)
    lw $a2, 0x1C($sp)
    lui $a0, %hi(scene_draw_list_2)
    sh $zero, 0x8($a2)
    lw $t7, 0x24($sp)
    lui $a1, %hi(FigureDrawOnBoard)
    sh $t7, 0x4($a2)
    lw $t8, 0x28($sp)
    addiu $a1, $a1, %lo(FigureDrawOnBoard)
    addiu $a0, $a0, %lo(scene_draw_list_2)
    jal DrawQueueAdd
     sh $t8, 0x6($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80042A00 FigureShowAgain
# WHAT IT DOES: The same as FigureShow.
# HOW: The same code a second time.
# Entry: index, which figure. Exit: nothing.
.section .text.FigureShowAgain, "ax", @progbits
.globl FigureShowAgain
FigureShowAgain:
    sll $t6, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addiu $sp, $sp, -0x20
    addu $a0, $a0, $t6
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    jal MemoryAddress
     nop
    move $a0, $v0
    jal FigurePose
     sw $v0, 0x1C($sp)
    lw $a2, 0x1C($sp)
    lui $a0, %hi(scene_draw_list_2)
    lui $a1, %hi(FigureDraw)
    addiu $a1, $a1, %lo(FigureDraw)
    addiu $a0, $a0, %lo(scene_draw_list_2)
    jal DrawQueueAdd
     sh $zero, 0x8($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80042A58 FigureShowInView
# WHAT IT DOES: Has a figure drawn this frame in a view of the caller's choice.
# HOW: As FigureShow.
# Entry: index, which figure; view, 0 to 3. Exit: nothing.
.section .text.FigureShowInView, "ax", @progbits
.globl FigureShowInView
FigureShowInView:
    sll $t6, $a0, 1
    lui $a0, %hi(loaded_blocks+0x5A)
    addiu $sp, $sp, -0x20
    addu $a0, $a0, $t6
    sw $ra, 0x14($sp)
    lh $a0, %lo(loaded_blocks+0x5A)($a0)
    jal MemoryAddress
     sw $a1, 0x24($sp)
    move $a0, $v0
    jal FigurePose
     sw $v0, 0x1C($sp)
    lw $a2, 0x1C($sp)
    lw $t7, 0x24($sp)
    lui $a0, %hi(scene_draw_list_2)
    lui $a1, %hi(FigureDraw)
    addiu $a1, $a1, %lo(FigureDraw)
    addiu $a0, $a0, %lo(scene_draw_list_2)
    jal DrawQueueAdd
     sh $t7, 0x8($a2)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x20
    jr $ra
     nop

# @routine 80042AB4 FigureAssemble
# WHAT IT DOES: Puts a figure together: which part hangs on which, and the pose it
#   stands in.
# HOW: The fourteen parents are written out; the places come from the rider's list
#   in figure_standing_poses, with no turns.
# Entry: the figure, its rider set. Exit: nothing.
.section .text.FigureAssemble, "ax", @progbits
.globl FigureAssemble
FigureAssemble:
    lhu $t3, 0x2($a0)
    li $a3, 0x1
    li $t0, 0x6
    li $a2, -0x1
    li $t6, 0x2
    li $t7, 0x4
    li $t8, 0x8
    li $t9, 0xA
    li $t1, 0x3
    li $t2, 0x5
    lui $v0, %hi(figure_standing_poses)
    sll $t4, $t3, 2
    sb $a2, 0x1C($a0)
    sb $a2, 0x30($a0)
    sb $a3, 0x44($a0)
    sb $t6, 0x58($a0)
    sb $a3, 0x6C($a0)
    sb $t7, 0x80($a0)
    sb $a3, 0x94($a0)
    sb $t0, 0xA8($a0)
    sb $t0, 0xBC($a0)
    sb $t8, 0xD0($a0)
    sb $t0, 0xE4($a0)
    sb $t9, 0xF8($a0)
    sb $t1, 0x10C($a0)
    sb $t2, 0x120($a0)
    addu $v0, $v0, $t4
    lw $v0, %lo(figure_standing_poses)($v0)
    li $a2, 0xE
    move $v1, $zero
    move $a1, $a0
1:
    sh $zero, 0x22($a1)
    lh $a0, 0x22($a1)
    addiu $v1, $v1, 0x2
    sh $a0, 0x20($a1)
    sh $a0, 0x1E($a1)
    lh $t5, 0x0($v0)
    addiu $v0, $v0, 0xC
    sll $t6, $t5, 16
    sw $t6, 0x24($a1)
    lh $t7, -0xA($v0)
    addiu $a1, $a1, 0x28
    sll $t8, $t7, 16
    sw $t8, 0x0($a1)
    lh $t9, -0x8($v0)
    sh $zero, 0xE($a1)
    lh $a0, 0xE($a1)
    sll $t1, $t9, 16
    sw $t1, 0x4($a1)
    sh $a0, 0xC($a1)
    sh $a0, 0xA($a1)
    lh $t2, -0x6($v0)
    nop
    sll $t3, $t2, 16
    sw $t3, 0x10($a1)
    lh $t4, -0x4($v0)
    nop
    sll $t5, $t4, 16
    sw $t5, 0x14($a1)
    lh $t6, -0x2($v0)
    nop
    sll $t7, $t6, 16
    bne $v1, $a2, 1b
     sw $t7, 0x18($a1)
    jr $ra
     nop
