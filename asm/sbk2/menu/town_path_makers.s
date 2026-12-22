# Four routines that move something along a round line and write down where it has
# been, in the form of the townspeople's paths. Nothing is known to use them.

.set noreorder
.set noat
.set nomacro

# @routine 8002B598 PathMakerCircle
# WHAT IT DOES: Makes the path of a circle around the middle. Nothing is known to reach it.
# HOW: Moves a little across the line to the middle each frame, writes every eighth place down, and sets the count when the angle is that of the end.
# Entry: what moves. Exit: the path in made_path.
.section .text.PathMakerCircle, "ax", @progbits
.globl PathMakerCircle
PathMakerCircle:
    addiu $sp, $sp, -0x50
    sw $s3, 0x44($sp)
    addu $s3, $a0, $zero
    lui $a0, %hi(path_maker_frames)
    lw $a0, %lo(path_maker_frames)($a0)
    sw $ra, 0x48($sp)
    sw $s2, 0x40($sp)
    sw $s1, 0x3C($sp)
    andi $v0, $a0, 0x7
    bne $v0, $zero, 2f
     sw $s0, 0x38($sp)
    bgez $a0, 1f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0x7
1:
    lh $v1, 0x14($s3)
    sra $v0, $v0, 3
    sll $a1, $v0, 2
    lui $v0, %hi(made_path+0x2)
    addiu $v0, $v0, %lo(made_path+0x2)
    lui $at, %hi(made_path+0x2)
    addu $at, $at, $a1
    sh $v1, %lo(made_path+0x2)($at)
    lh $v1, 0x1C($s3)
    addiu $v0, $v0, 0x2
    addu $v0, $a1, $v0
    sh $v1, 0x0($v0)
2:
    addiu $s0, $sp, 0x20
    addu $a0, $s0, $zero
    addiu $s2, $s3, 0x14
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s1, $sp, 0x10
    addu $a0, $s1, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x28($sp)
    li $v1, 0x18
    sra $v0, $v0, 8
    mult $v0, $v1
    mflo $v0
    lw $v1, 0x20($sp)
    li $a0, -0x18
    sra $v1, $v1, 8
    mult $v1, $a0
    mflo $v1
    lui $a0, 0x3531                      # 0x3531DEC1
    ori $a0, $a0, 0xDEC1
    mult $v0, $a0
    addu $a1, $s1, $zero
    mfhi $a3
    li $a2, 0xC
    sra $v0, $v0, 31
    mult $v1, $a0
    addu $a0, $s2, $zero
    sra $a3, $a3, 12
    subu $t0, $a3, $v0
    sll $t1, $t0, 12
    lw $v0, 0x10($sp)
    lw $a3, 0x18($sp)
    sra $v1, $v1, 31
    addu $v0, $v0, $t1
    sw $v0, 0x10($sp)
    mfhi $t2
    sra $t0, $t2, 12
    subu $t0, $t0, $v1
    sll $v0, $t0, 12
    addu $a3, $a3, $v0
    jal memcpy
     sw $a3, 0x18($sp)
    lw $a0, 0x10($sp)
    lui $v0, %hi(path_maker_frames)
    lw $v0, %lo(path_maker_frames)($v0)
    lw $a1, 0x18($sp)
    addiu $v0, $v0, 0x1
    lui $at, %hi(path_maker_frames)
    jal DirectionOfLine
     sw $v0, %lo(path_maker_frames)($at)
    addiu $v0, $v0, -0xBB0
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x450
    beq $v0, $zero, 4f
     nop
    lui $a0, %hi(path_maker_frames)
    lw $a0, %lo(path_maker_frames)($a0)
    lui $a2, %hi(made_path)
    addiu $a2, $a2, %lo(made_path)
    bgez $a0, 3f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0x7
3:
    sra $a1, $v0, 3
    andi $v0, $a0, 0x7
    beq $v0, $zero, 4f
     sh $a1, 0x0($a2)
    addiu $v0, $a2, 0x6
    lh $v1, 0x14($s3)
    sll $a1, $a1, 2
    addu $v0, $a1, $v0
    sh $v1, 0x0($v0)
    lh $v0, 0x1C($s3)
    addiu $v1, $a2, 0x8
    addu $v1, $a1, $v1
    sh $v0, 0x0($v1)
    lhu $v0, 0x0($a2)
    addiu $v0, $v0, 0x1
    sh $v0, 0x0($a2)
4:
    lw $ra, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50

# @routine 8002B760 PathMakerSway
# WHAT IT DOES: Makes the path of a circle with a sway in it. Nothing is known to reach it.
# HOW: As PathMakerCircle, but the circle is kept apart and a sine is added to its z.
# Entry: what moves. Exit: the path in made_path.
.section .text.PathMakerSway, "ax", @progbits
.globl PathMakerSway
PathMakerSway:
    addiu $sp, $sp, -0x38
    sw $s1, 0x2C($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(path_maker_frames)
    lw $a0, %lo(path_maker_frames)($a0)
    sw $ra, 0x34($sp)
    sw $s2, 0x30($sp)
    andi $v0, $a0, 0x7
    bne $v0, $zero, 2f
     sw $s0, 0x28($sp)
    bgez $a0, 1f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0x7
1:
    lh $v1, 0x14($s1)
    sra $v0, $v0, 3
    sll $a1, $v0, 2
    lui $v0, %hi(made_path+0x2)
    addiu $v0, $v0, %lo(made_path+0x2)
    lui $at, %hi(made_path+0x2)
    addu $at, $at, $a1
    sh $v1, %lo(made_path+0x2)($at)
    lh $v1, 0x1C($s1)
    addiu $v0, $v0, 0x2
    addu $v0, $a1, $v0
    sh $v1, 0x0($v0)
2:
    addiu $s0, $sp, 0x10
    addu $a0, $s0, $zero
    lui $s2, %hi(path_line_place)
    addiu $s2, $s2, %lo(path_line_place)
    addu $a1, $s2, $zero
    jal memcpy
     li $a2, 0xC
    lw $v0, 0x18($sp)
    sra $v0, $v0, 8
    sll $a0, $v0, 4
    bltzl $a0, 3f
     addiu $a0, $a0, 0x3FFF
3:
    lw $v0, 0x10($sp)
    li $v1, -0x10
    sra $v0, $v0, 8
    mult $v0, $v1
    mflo $a1
    lw $v0, 0x0($s2)
    sra $a3, $a0, 14
    sll $v1, $a3, 12
    addu $v0, $v0, $v1
    bgez $a1, 4f
     sw $v0, 0x0($s2)
    addiu $a1, $a1, 0x3FFF
4:
    sra $a3, $a1, 14
    addu $a0, $s0, $zero
    addu $a1, $s2, $zero
    lui $v0, %hi(path_line_place_z)
    lw $v0, %lo(path_line_place_z)($v0)
    sll $v1, $a3, 12
    addu $v0, $v0, $v1
    lui $at, %hi(path_line_place_z)
    sw $v0, %lo(path_line_place_z)($at)
    jal memcpy
     li $a2, 0xC
    lui $a0, %hi(path_maker_sway)
    jal Sine
     lh $a0, %lo(path_maker_sway)($a0)
    srl $v1, $v0, 31
    addu $v1, $v1, $v0
    sra $v1, $v1, 1
    sll $a3, $v1, 8
    addiu $a0, $s1, 0x14
    addu $a1, $s0, $zero
    lw $v0, 0x18($sp)
    lui $v1, %hi(path_maker_sway)
    lhu $v1, %lo(path_maker_sway)($v1)
    addu $v0, $v0, $a3
    addiu $v1, $v1, 0x40
    andi $v1, $v1, 0x1FFF
    sw $v0, 0x18($sp)
    lui $at, %hi(path_maker_sway)
    sh $v1, %lo(path_maker_sway)($at)
    jal memcpy
     li $a2, 0xC
    lw $a0, 0x0($s2)
    lui $v0, %hi(path_maker_frames)
    lw $v0, %lo(path_maker_frames)($v0)
    lui $a1, %hi(path_line_place_z)
    lw $a1, %lo(path_line_place_z)($a1)
    addiu $v0, $v0, 0x1
    lui $at, %hi(path_maker_frames)
    jal DirectionOfLine
     sw $v0, %lo(path_maker_frames)($at)
    addiu $v0, $v0, -0xC18
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x3E8
    beq $v0, $zero, 6f
     nop
    lui $a0, %hi(path_maker_frames)
    lw $a0, %lo(path_maker_frames)($a0)
    lui $a2, %hi(made_path)
    addiu $a2, $a2, %lo(made_path)
    bgez $a0, 5f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0x7
5:
    sra $a1, $v0, 3
    andi $v0, $a0, 0x7
    beq $v0, $zero, 6f
     sh $a1, 0x0($a2)
    addiu $v0, $a2, 0x6
    lh $v1, 0x14($s1)
    sll $a1, $a1, 2
    addu $v0, $a1, $v0
    sh $v1, 0x0($v0)
    lh $v0, 0x1C($s1)
    addiu $v1, $a2, 0x8
    addu $v1, $a1, $v1
    sh $v0, 0x0($v1)
    lhu $v0, 0x0($a2)
    addiu $v0, $v0, 0x1
    sh $v0, 0x0($a2)
6:
    lw $ra, 0x34($sp)
    lw $s2, 0x30($sp)
    lw $s1, 0x2C($sp)
    lw $s0, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x38

# @routine 8002B94C PathMakerLongRound
# WHAT IT DOES: Makes the path of a long round line. Nothing is known to reach it.
# HOW: Writes every frame's place down; the line goes further to the sides than along z, and is set 68 units back. It ends between 16 and 32 units to the side.
# Entry: what moves. Exit: the path in made_path.
.section .text.PathMakerLongRound, "ax", @progbits
.globl PathMakerLongRound
PathMakerLongRound:
    lui $v0, %hi(path_maker_frames)
    lw $v0, %lo(path_maker_frames)($v0)
    addiu $sp, $sp, -0x58
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    sw $s0, 0x38($sp)
    addiu $s0, $sp, 0x20
    addu $a0, $s0, $zero
    sw $s4, 0x48($sp)
    lui $s4, %hi(path_line_place)
    addiu $s4, $s4, %lo(path_line_place)
    addu $a1, $s4, $zero
    sw $ra, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    lh $v1, 0x14($s1)
    li $a2, 0xC
    lui $s2, %hi(made_path+0x2)
    addiu $s2, $s2, %lo(made_path+0x2)
    sll $v0, $v0, 2
    lui $at, %hi(made_path+0x2)
    addu $at, $at, $v0
    sh $v1, %lo(made_path+0x2)($at)
    lh $v1, 0x1C($s1)
    addiu $s5, $s2, 0x2
    addu $v0, $v0, $s5
    jal memcpy
     sh $v1, 0x0($v0)
    addiu $s3, $sp, 0x10
    addu $a0, $s3, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    lw $v1, 0x28($sp)
    lui $v0, 0x9249                      # 0x92492493
    ori $v0, $v0, 0x2493
    sra $v1, $v1, 8
    sll $v1, $v1, 3
    mult $v1, $v0
    lw $v0, 0x20($sp)
    mfhi $a2
    li $a0, -0x8
    sra $v0, $v0, 8
    mult $v0, $a0
    mflo $a1
    addu $v0, $a2, $v1
    sra $v0, $v0, 7
    sra $v1, $v1, 31
    lw $a0, 0x10($sp)
    subu $v1, $v0, $v1
    sll $v0, $v1, 12
    addu $a0, $a0, $v0
    bgez $a1, 1f
     sw $a0, 0x10($sp)
    addiu $a1, $a1, 0x7FF
1:
    sra $v1, $a1, 11
    addu $a0, $s4, $zero
    addu $a1, $s3, $zero
    lw $v0, 0x18($sp)
    li $a2, 0xC
    sll $v1, $v1, 12
    addu $v0, $v0, $v1
    jal memcpy
     sw $v0, 0x18($sp)
    lw $v0, 0x10($sp)
    sw $v0, 0x14($s1)
    lw $v0, 0x18($sp)
    lui $v1, 0xFFBC                      # 0xFFBC0000
    addu $v0, $v0, $v1
    sw $v0, 0x1C($s1)
    lui $v0, %hi(path_maker_frames)
    lw $v0, %lo(path_maker_frames)($v0)
    lw $v1, 0x18($sp)
    addiu $a1, $v0, 0x1
    lui $at, %hi(path_maker_frames)
    sw $a1, %lo(path_maker_frames)($at)
    blez $v1, 2f
     lui $v0, 0xFFEF                      # 0xFFEFFFFF
    ori $v0, $v0, 0xFFFF
    lw $v1, 0x10($sp)
    lui $a0, 0xF                         # 0x000FFFFE
    ori $a0, $a0, 0xFFFE
    addu $v1, $v1, $v0
    sltu $a0, $a0, $v1
    bne $a0, $zero, 2f
     sll $v0, $a1, 2
    lui $at, %hi(made_path)
    sh $a1, %lo(made_path)($at)
    lh $a0, 0x14($s1)
    addu $v1, $v0, $s2
    sh $a0, 0x0($v1)
    lh $v1, 0x1C($s1)
    addu $v0, $v0, $s5
    sh $v1, 0x0($v0)
2:
    lw $ra, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58

# @routine 8002BAEC PathMakerTurnAbout
# WHAT IT DOES: Makes the path of a circle that is turned about once. Nothing is known to reach it.
# HOW: As PathMakerCircle; near the angle 0 it goes the other way from then on.
# Entry: what moves. Exit: the path in made_path, path_maker_turned set when it has turned about.
.section .text.PathMakerTurnAbout, "ax", @progbits
.globl PathMakerTurnAbout
PathMakerTurnAbout:
    addiu $sp, $sp, -0x50
    sw $s1, 0x3C($sp)
    addu $s1, $a0, $zero
    lui $a0, %hi(path_maker_frames)
    lw $a0, %lo(path_maker_frames)($a0)
    sw $ra, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s2, 0x40($sp)
    andi $v0, $a0, 0x7
    bne $v0, $zero, 2f
     sw $s0, 0x38($sp)
    bgez $a0, 1f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0x7
1:
    lh $v1, 0x14($s1)
    sra $v0, $v0, 3
    sll $a1, $v0, 2
    lui $v0, %hi(made_path+0x2)
    addiu $v0, $v0, %lo(made_path+0x2)
    lui $at, %hi(made_path+0x2)
    addu $at, $at, $a1
    sh $v1, %lo(made_path+0x2)($at)
    lh $v1, 0x1C($s1)
    addiu $v0, $v0, 0x2
    addu $v0, $a1, $v0
    sh $v1, 0x0($v0)
2:
    addiu $s0, $sp, 0x20
    addu $a0, $s0, $zero
    addiu $s3, $s1, 0x14
    addu $a1, $s3, $zero
    jal memcpy
     li $a2, 0xC
    addiu $s2, $sp, 0x10
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    lui $v0, %hi(path_maker_turned)
    lw $v0, %lo(path_maker_turned)($v0)
    beq $v0, $zero, 3f
     li $v1, 0x18
    li $v1, -0x18
3:
    lw $a3, 0x28($sp)
    sll $v1, $v1, 24
    sra $v1, $v1, 24
    sra $a3, $a3, 8
    mult $v1, $a3
    mflo $a3
    lw $v0, 0x20($sp)
    subu $v1, $zero, $v1
    sra $v0, $v0, 8
    mult $v1, $v0
    mflo $v1
    lui $v0, 0x3531                      # 0x3531DEC1
    ori $v0, $v0, 0xDEC1
    mult $a3, $v0
    addu $a0, $s3, $zero
    mfhi $t0
    addu $a1, $s2, $zero
    li $a2, 0xC
    mult $v1, $v0
    sra $a3, $a3, 31
    sra $v0, $t0, 12
    subu $t0, $v0, $a3
    sll $t1, $t0, 12
    lw $v0, 0x10($sp)
    lw $a3, 0x18($sp)
    sra $v1, $v1, 31
    addu $v0, $v0, $t1
    sw $v0, 0x10($sp)
    mfhi $t2
    sra $t0, $t2, 12
    subu $t0, $t0, $v1
    sll $v0, $t0, 12
    addu $a3, $a3, $v0
    jal memcpy
     sw $a3, 0x18($sp)
    lw $a0, 0x10($sp)
    lui $v0, %hi(path_maker_frames)
    lw $v0, %lo(path_maker_frames)($v0)
    lw $a1, 0x18($sp)
    addiu $v0, $v0, 0x1
    lui $at, %hi(path_maker_frames)
    jal DirectionOfLine
     sw $v0, %lo(path_maker_frames)($at)
    addu $v1, $v0, $zero
    addiu $v0, $v1, -0x1001
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x450
    beql $v0, $zero, 5f
     addiu $v0, $v1, -0x81
    lui $a0, %hi(path_maker_frames)
    lw $a0, %lo(path_maker_frames)($a0)
    lui $a2, %hi(made_path)
    addiu $a2, $a2, %lo(made_path)
    bgez $a0, 4f
     addu $v0, $a0, $zero
    addiu $v0, $a0, 0x7
4:
    sra $a1, $v0, 3
    andi $v0, $a0, 0x7
    beq $v0, $zero, 6f
     sh $a1, 0x0($a2)
    addiu $v0, $a2, 0x6
    lh $v1, 0x14($s1)
    sll $a1, $a1, 2
    addu $v0, $a1, $v0
    sh $v1, 0x0($v0)
    lh $v0, 0x1C($s1)
    addiu $v1, $a2, 0x8
    addu $v1, $a1, $v1
    sh $v0, 0x0($v1)
    lhu $v0, 0x0($a2)
    addiu $v0, $v0, 0x1
    j 6f
     sh $v0, 0x0($a2)
5:
    andi $v0, $v0, 0xFFFF
    sltiu $v0, $v0, 0x1F
    beq $v0, $zero, 6f
     li $v0, 0x1
    lui $at, %hi(path_maker_turned)
    sw $v0, %lo(path_maker_turned)($at)
6:
    lw $ra, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x50
