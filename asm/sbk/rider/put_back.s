# A rider who left the course: the screen fades out, he is set down on the
# track again, and the screen fades back in.

.set noreorder
.set noat
.set nomacro

# @routine 800936D4 RiderPutBackStuck
# WHAT IT DOES: State 6 of a rider: he is stuck where he may not be, and is
#   put back on the track behind a fade.
# HOW: state_part counts the steps: wait 60 frames, less an eighth for each rider
#   ahead of him; ask for the dark and, once it is there, try the stretch he was on
#   and the ones before it until one may be stood on; wait for the light. He
#   drops all the while.
# Entry: the rider. Exit: nothing; state is 0 at the end.
.section .text.RiderPutBackStuck, "ax", @progbits
.globl RiderPutBackStuck
RiderPutBackStuck:
    addiu $sp, $sp, -0x40
    sw $ra, 0x2C($sp)
    sw $s2, 0x28($sp)
    sw $s1, 0x24($sp)
    sw $s0, 0x20($sp)
    lh $v0, 0x302($a0)
    move $s0, $a0
    bne $v0, $zero, 3f
     addiu $t6, $v0, 0x1
    lw $t8, 0x2FC($a0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t9, $t8, $at
    lui $at, 0x4                         # 0x00042000
    ori $at, $at, 0x2000
    li $t7, 0x3C
    sw $t9, 0x2FC($a0)
    or $t1, $t9, $at
    sh $t6, 0x302($a0)
    sw $t7, 0x7C($a0)
    sw $t1, 0x2FC($a0)
    sh $zero, 0x304($a0)
    lhu $a0, 0x0($a0)
    jal CameraSetMode
     li $a1, 0x4
    lh $t2, 0x502($s0)
    lb $t3, 0x14($s0)
    sw $zero, 0x60($s0)
    bne $t3, $zero, 1f
     sh $t2, 0x2E8($s0)
    lh $a0, 0x0($s0)
    lb $a1, 0x330($s0)
    jal LandingSprayMake
     nop
1:
    lw $v0, 0x7C($s0)
    lb $t4, 0x509($s0)
    li $t8, 0x2
    multu $v0, $t4
    sh $t8, 0x604($s0)
    sb $zero, 0x608($s0)
    move $a0, $s0
    li $a1, 0x20
    mflo $t5
    bgez $t5, 2f
     sra $t6, $t5, 3
    addiu $at, $t5, 0x7
    sra $t6, $at, 3
2:
    subu $t7, $v0, $t6
    jal RiderMotionStart
     sw $t7, 0x7C($s0)
3:
    lh $v0, 0x304($s0)
    li $at, 0x1
    beq $v0, $zero, 4f
     nop
    beq $v0, $at, 6f
     li $at, 0x2
    beq $v0, $at, 10f
     lui $t3, %hi(first_view_fade)
    b 13f
     lw $t4, 0x44($s0)
4:
    lw $t9, 0x7C($s0)
    nop
    addiu $t0, $t9, -0x1
    bne $t0, $zero, 5f
     sw $t0, 0x7C($s0)
    lh $t2, 0x304($s0)
    nop
    addiu $t3, $t2, 0x1
    sh $t3, 0x304($s0)
5:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 12f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x21
    b 13f
     lw $t4, 0x44($s0)
6:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 7f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x21
7:
    lhu $t6, 0x0($s0)
    lw $t4, 0x2FC($s0)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    lui $at, 0x8                         # 0x00080000
    subu $t7, $t7, $t6
    sll $t7, $t7, 4
    lui $t8, %hi(first_view_fade)
    or $t5, $t4, $at
    sw $t5, 0x2FC($s0)
    addu $t8, $t8, $t7
    lh $t8, %lo(first_view_fade)($t8)
    li $at, 0xFF
    bne $t8, $at, 12f
     addiu $s2, $s0, 0x1C
    lh $t9, 0x304($s0)
    lh $t1, 0x2E8($s0)
    addiu $t0, $t9, 0x1
    sh $t0, 0x304($s0)
    sw $zero, 0x74($s0)
    sh $t1, 0x502($s0)
    addiu $a2, $s0, 0x20
    addiu $a3, $s0, 0x24
    sw $a3, 0x30($sp)
    sw $a2, 0x34($sp)
    addiu $s1, $s0, 0x2EC
8:
    lw $a2, 0x34($sp)
    lw $a3, 0x30($sp)
    lh $a0, 0x502($s0)
    sw $s1, 0x10($sp)
    jal SegmentCornerGet
     move $a1, $s2
    jal RiderGroundIsSafe
     move $a0, $s0
    bne $v0, $zero, 9f
     nop
    lh $t2, 0x502($s0)
    nop
    addiu $t3, $t2, -0x1
    b 8b
     sh $t3, 0x502($s0)
9:
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal GroundHeight
     nop
    sw $v0, 0x20($s0)
    lw $at, 0x0($s2)
    lw $t6, 0x2FC($s0)
    sw $at, 0x34($s0)
    lw $t5, 0x4($s2)
    move $a0, $s0
    sw $t5, 0x38($s0)
    lw $at, 0x8($s2)
    sw $zero, 0x40($s0)
    sw $at, 0x3C($s0)
    li $at, -0x401
    and $t7, $t6, $at
    sw $zero, 0x44($s0)
    sw $zero, 0x48($s0)
    sw $t7, 0x2FC($s0)
    sh $zero, 0x2EE($s0)
    move $a1, $zero
    jal RiderLeanIntoTurn
     move $a2, $zero
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
    jal RiderMotionOnce
     move $a0, $s0
    lhu $a0, 0x0($s0)
    jal CameraSetMode
     li $a1, 0x1
    lui $t8, 0x4                         # 0x00040000
    b 12f
     sw $t8, 0x60($s0)
10:
    lhu $t1, 0x0($s0)
    lw $t9, 0x2FC($s0)
    sll $t2, $t1, 2
    subu $t2, $t2, $t1
    lui $at, 0xFFF7                      # 0xFFF7FFFF
    sll $t2, $t2, 2
    ori $at, $at, 0xFFFF
    subu $t2, $t2, $t1
    sll $t2, $t2, 4
    and $t0, $t9, $at
    sw $t0, 0x2FC($s0)
    addu $t3, $t3, $t2
    lh $t3, %lo(first_view_fade)($t3)
    nop
    bne $t3, $zero, 11f
     nop
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    sh $zero, 0x304($s0)
    sw $zero, 0x2FC($s0)
11:
    jal RiderMotionOnce
     move $a0, $s0
12:
    lw $t4, 0x44($s0)
13:
    lw $t5, 0x260($s0)
    lw $t7, 0x20($s0)
    subu $t6, $t4, $t5
    addu $t9, $t7, $t6
    sw $t6, 0x44($s0)
    sw $t9, 0x20($s0)
    lw $ra, 0x2C($sp)
    lw $s2, 0x28($sp)
    lw $s1, 0x24($sp)
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40

# @routine 800939E0 RiderPutBackFallen
# WHAT IT DOES: State 0x1C of a rider: he falls down off the course and is
#   put back on the track behind a fade.
# HOW: state_step counts the steps: the fall, sliding out, lying for 60 frames
#   less an eighth for each rider ahead of him, the dark and the search as in
#   RiderPutBackStuck, and the light.
# Entry: the rider. Exit: nothing; state is 0 at the end.
# @table 800E19F4 RiderPutBackFallen_table
.section .text.RiderPutBackFallen, "ax", @progbits
.globl RiderPutBackFallen
RiderPutBackFallen:
    addiu $sp, $sp, -0x40
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $t6, 0x44($a0)
    lw $t7, 0x260($a0)
    lw $t9, 0x20($a0)
    lh $v0, 0x302($a0)
    subu $t8, $t6, $t7
    addu $t1, $t9, $t8
    sltiu $at, $v0, 0x6
    move $s0, $a0
    sw $t8, 0x44($a0)
    beq $at, $zero, 15f
     sw $t1, 0x20($a0)
    sll $t2, $v0, 2
    lui $at, %hi(RiderPutBackFallen_table)
    addu $at, $at, $t2
    lw $t2, %lo(RiderPutBackFallen_table)($at)
    nop
    jr $t2
     nop
1:
    lw $t4, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t5, $t4, $at
    lui $at, 0x4                         # 0x00042000
    ori $at, $at, 0x2000
    addiu $t3, $v0, 0x1
    sw $t5, 0x2FC($s0)
    or $t7, $t5, $at
    sh $t3, 0x302($s0)
    sw $t7, 0x2FC($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0xE
    jal RiderMotionOnce
     move $a0, $s0
    lh $t8, 0x502($s0)
    lhu $a0, 0x0($s0)
    addiu $t9, $t8, 0x2
    sw $t9, 0x80($s0)
    jal CameraSetMode
     li $a1, 0x4
    lb $t0, 0x14($s0)
    sw $zero, 0x60($s0)
    bne $t0, $zero, 2f
     nop
    lh $a0, 0x0($s0)
    lb $a1, 0x330($s0)
    jal LandingSprayMake
     nop
2:
    lh $t1, 0x502($s0)
    li $t2, 0x2
    sh $t2, 0x604($s0)
    sb $zero, 0x608($s0)
    sh $t1, 0x2E8($s0)
3:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 4f
     move $a0, $s0
    lh $t3, 0x302($s0)
    li $a1, 0xF
    addiu $t4, $t3, 0x1
    jal RiderMotionStart
     sh $t4, 0x302($s0)
4:
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lui $t5, 0x2                         # 0x00020000
    sw $t5, 0x314($s0)
    li $t6, 0x2000
    sw $t6, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x2000
    jal RiderPushAndFrictionPlain
     li $a3, 0x2000
    lw $t7, 0x1C($s0)
    lw $t8, 0x40($s0)
    lw $t0, 0x20($s0)
    lw $t1, 0x44($s0)
    lw $t3, 0x24($s0)
    lw $t4, 0x48($s0)
    addu $t9, $t7, $t8
    addu $t2, $t0, $t1
    addu $t5, $t3, $t4
    sw $t9, 0x1C($s0)
    sw $t2, 0x20($s0)
    b 15f
     sw $t5, 0x24($s0)
5:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 7f
     nop
    lb $t8, 0x509($s0)
    li $v0, 0x3C
    multu $t8, $v0
    lh $t6, 0x302($s0)
    move $a0, $s0
    addiu $t7, $t6, 0x1
    sh $t7, 0x302($s0)
    li $a1, 0x20
    mflo $t9
    bgez $t9, 6f
     sra $t0, $t9, 3
    addiu $at, $t9, 0x7
    sra $t0, $at, 3
6:
    subu $t1, $v0, $t0
    jal RiderMotionStart
     sw $t1, 0x7C($s0)
7:
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lui $t2, 0x2                         # 0x00020000
    sw $t2, 0x314($s0)
    li $t3, 0x2000
    sw $t3, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x2000
    jal RiderPushAndFrictionPlain
     li $a3, 0x2000
    lw $t4, 0x1C($s0)
    lw $t5, 0x40($s0)
    lw $t7, 0x20($s0)
    lw $t8, 0x44($s0)
    lw $t0, 0x24($s0)
    lw $t1, 0x48($s0)
    addu $t6, $t4, $t5
    addu $t9, $t7, $t8
    addu $t2, $t0, $t1
    sw $t6, 0x1C($s0)
    sw $t9, 0x20($s0)
    b 15f
     sw $t2, 0x24($s0)
8:
    lw $t3, 0x7C($s0)
    move $a0, $s0
    addiu $t4, $t3, -0x1
    jal RiderMotionOnce
     sw $t4, 0x7C($s0)
    beq $v0, $zero, 9f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x21
9:
    lw $t5, 0x7C($s0)
    nop
    bne $t5, $zero, 16f
     lw $ra, 0x24($sp)
    lh $t6, 0x302($s0)
    nop
    addiu $t7, $t6, 0x1
    b 15f
     sh $t7, 0x302($s0)
10:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 11f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x21
11:
    lhu $t0, 0x0($s0)
    lw $t8, 0x2FC($s0)
    sll $t1, $t0, 2
    subu $t1, $t1, $t0
    sll $t1, $t1, 2
    lui $at, 0x8                         # 0x00080000
    subu $t1, $t1, $t0
    sll $t1, $t1, 4
    lui $t2, %hi(first_view_fade)
    or $t9, $t8, $at
    sw $t9, 0x2FC($s0)
    addu $t2, $t2, $t1
    lh $t2, %lo(first_view_fade)($t2)
    li $at, 0xFF
    bne $t2, $at, 15f
     addiu $a1, $s0, 0x1C
    lh $t3, 0x302($s0)
    lh $t5, 0x2E8($s0)
    addiu $t4, $t3, 0x1
    sh $t4, 0x302($s0)
    sh $t5, 0x502($s0)
    addiu $a2, $s0, 0x20
    addiu $a3, $s0, 0x24
    addiu $v0, $s0, 0x2EC
    sw $v0, 0x2C($sp)
    sw $a3, 0x30($sp)
    sw $a2, 0x34($sp)
    sw $a1, 0x38($sp)
12:
    lw $v0, 0x2C($sp)
    lw $a1, 0x38($sp)
    lw $a2, 0x34($sp)
    lw $a3, 0x30($sp)
    lh $a0, 0x502($s0)
    jal SegmentCornerGet
     sw $v0, 0x10($sp)
    jal RiderGroundIsSafe
     move $a0, $s0
    bne $v0, $zero, 13f
     nop
    lh $t6, 0x502($s0)
    nop
    addiu $t7, $t6, -0x1
    b 12b
     sh $t7, 0x502($s0)
13:
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal GroundHeight
     nop
    sw $v0, 0x20($s0)
    lw $t8, 0x38($sp)
    lw $t1, 0x2FC($s0)
    lw $at, 0x0($t8)
    move $a0, $s0
    sw $at, 0x34($s0)
    lw $t0, 0x4($t8)
    move $a1, $zero
    sw $t0, 0x38($s0)
    lw $at, 0x8($t8)
    sw $zero, 0x40($s0)
    sw $at, 0x3C($s0)
    li $at, -0x401
    and $t2, $t1, $at
    sw $zero, 0x44($s0)
    sw $zero, 0x48($s0)
    sw $t2, 0x2FC($s0)
    sh $zero, 0x2EE($s0)
    jal RiderLeanIntoTurn
     move $a2, $zero
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
    jal RiderMotionOnce
     move $a0, $s0
    lhu $a0, 0x0($s0)
    jal CameraSetMode
     li $a1, 0x1
    lui $t3, 0x4                         # 0x00040000
    b 15f
     sw $t3, 0x60($s0)
14:
    lhu $t6, 0x0($s0)
    lw $t4, 0x2FC($s0)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    lui $at, 0xFFF7                      # 0xFFF7FFFF
    sll $t7, $t7, 2
    ori $at, $at, 0xFFFF
    subu $t7, $t7, $t6
    sll $t7, $t7, 4
    lui $t9, %hi(first_view_fade)
    and $t5, $t4, $at
    sw $t5, 0x2FC($s0)
    addu $t9, $t9, $t7
    lh $t9, %lo(first_view_fade)($t9)
    move $a0, $s0
    bne $t9, $zero, 16f
     lw $ra, 0x24($sp)
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    jal RiderMotionOnce
     sh $zero, 0x304($s0)
    sw $zero, 0x2FC($s0)
15:
    lw $ra, 0x24($sp)
16:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x40
.section .rodata.RiderPutBackFallen_table, "a", @progbits
RiderPutBackFallen_table:
    .word 1b
    .word 3b
    .word 5b
    .word 8b
    .word 10b
    .word 14b

# @routine 80093E0C RiderPutBackAhead
# WHAT IT DOES: State 9 of a rider: as RiderPutBackFallen, but he is set down two
#   stretches further on than he fell, a little way from its middle.
# HOW: The place comes from the stretch in state_value without a search; the height
#   is still read with the old stretch in path_piece. Then he is moved 0x240000
#   against his heading.
# Entry: the rider. Exit: nothing; state is 0 at the end.
# @table 800E1A0C RiderPutBackAhead_table
.section .text.RiderPutBackAhead, "ax", @progbits
.globl RiderPutBackAhead
RiderPutBackAhead:
    addiu $sp, $sp, -0x48
    sw $ra, 0x24($sp)
    sw $s0, 0x20($sp)
    lw $t6, 0x44($a0)
    lw $t7, 0x260($a0)
    lw $t9, 0x20($a0)
    lh $v0, 0x302($a0)
    subu $t8, $t6, $t7
    addu $t2, $t9, $t8
    sltiu $at, $v0, 0x6
    move $s0, $a0
    sw $t8, 0x44($a0)
    beq $at, $zero, 13f
     sw $t2, 0x20($a0)
    sll $t3, $v0, 2
    lui $at, %hi(RiderPutBackAhead_table)
    addu $at, $at, $t3
    lw $t3, %lo(RiderPutBackAhead_table)($at)
    nop
    jr $t3
     nop
1:
    lw $t5, 0x2FC($s0)
    lui $at, 0xFE0C                      # 0xFE0C1FFB
    ori $at, $at, 0x1FFB
    and $t6, $t5, $at
    lui $at, 0x4                         # 0x00042000
    ori $at, $at, 0x2000
    addiu $t4, $v0, 0x1
    sw $t6, 0x2FC($s0)
    or $t8, $t6, $at
    sh $t4, 0x302($s0)
    sw $t8, 0x2FC($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0xE
    jal RiderMotionOnce
     move $a0, $s0
    lh $t9, 0x502($s0)
    lhu $a0, 0x0($s0)
    addiu $t1, $t9, 0x2
    sw $t1, 0x80($s0)
    jal CameraSetMode
     li $a1, 0x4
    lb $t2, 0x14($s0)
    sw $zero, 0x60($s0)
    bne $t2, $zero, 2f
     nop
    lh $a0, 0x0($s0)
    lb $a1, 0x330($s0)
    jal LandingSprayMake
     nop
2:
    lh $t3, 0x502($s0)
    li $t4, 0x2
    sh $t4, 0x604($s0)
    sb $zero, 0x608($s0)
    sh $t3, 0x2E8($s0)
3:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 4f
     move $a0, $s0
    lh $t5, 0x302($s0)
    li $a1, 0xF
    addiu $t6, $t5, 0x1
    jal RiderMotionStart
     sh $t6, 0x302($s0)
4:
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lui $t7, 0x2                         # 0x00020000
    sw $t7, 0x314($s0)
    li $t8, 0x2000
    sw $t8, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x2000
    jal RiderPushAndFrictionPlain
     li $a3, 0x2000
    lw $t9, 0x1C($s0)
    lw $t1, 0x40($s0)
    lw $t3, 0x20($s0)
    lw $t4, 0x44($s0)
    lw $t6, 0x24($s0)
    lw $t7, 0x48($s0)
    addu $t2, $t9, $t1
    addu $t5, $t3, $t4
    addu $t8, $t6, $t7
    sw $t2, 0x1C($s0)
    sw $t5, 0x20($s0)
    b 13f
     sw $t8, 0x24($s0)
5:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 7f
     nop
    lb $t2, 0x509($s0)
    li $v0, 0x3C
    multu $t2, $v0
    lh $t9, 0x302($s0)
    move $a0, $s0
    addiu $t1, $t9, 0x1
    sh $t1, 0x302($s0)
    li $a1, 0x20
    mflo $t3
    bgez $t3, 6f
     sra $t4, $t3, 3
    addiu $at, $t3, 0x7
    sra $t4, $at, 3
6:
    subu $t5, $v0, $t4
    jal RiderMotionStart
     sw $t5, 0x7C($s0)
7:
    lw $a1, 0x254($s0)
    move $a0, $s0
    jal RiderLeanIntoTurn
     move $a2, $zero
    lui $t6, 0x2                         # 0x00020000
    sw $t6, 0x314($s0)
    li $t7, 0x2000
    sw $t7, 0x10($sp)
    move $a0, $s0
    move $a1, $zero
    li $a2, 0x2000
    jal RiderPushAndFrictionPlain
     li $a3, 0x2000
    lw $t8, 0x1C($s0)
    lw $t9, 0x40($s0)
    lw $t2, 0x20($s0)
    lw $t3, 0x44($s0)
    lw $t5, 0x24($s0)
    lw $t6, 0x48($s0)
    addu $t1, $t8, $t9
    addu $t4, $t2, $t3
    addu $t7, $t5, $t6
    sw $t1, 0x1C($s0)
    sw $t4, 0x20($s0)
    b 13f
     sw $t7, 0x24($s0)
8:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 9f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x21
9:
    lw $t8, 0x7C($s0)
    nop
    addiu $t9, $t8, -0x1
    bne $t9, $zero, 13f
     sw $t9, 0x7C($s0)
    lh $t2, 0x302($s0)
    nop
    addiu $t3, $t2, 0x1
    b 13f
     sh $t3, 0x302($s0)
10:
    jal RiderMotionOnce
     move $a0, $s0
    beq $v0, $zero, 11f
     move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x21
11:
    lhu $t6, 0x0($s0)
    lw $t4, 0x2FC($s0)
    sll $t7, $t6, 2
    subu $t7, $t7, $t6
    sll $t7, $t7, 2
    lui $at, 0x8                         # 0x00080000
    subu $t7, $t7, $t6
    sll $t7, $t7, 4
    lui $t8, %hi(first_view_fade)
    or $t5, $t4, $at
    sw $t5, 0x2FC($s0)
    addu $t8, $t8, $t7
    lh $t8, %lo(first_view_fade)($t8)
    li $at, 0xFF
    bne $t8, $at, 13f
     addiu $a1, $s0, 0x1C
    lh $t9, 0x302($s0)
    lh $t2, 0x2E8($s0)
    lw $a0, 0x80($s0)
    addiu $t1, $t9, 0x1
    sh $t1, 0x302($s0)
    sh $t2, 0x502($s0)
    addiu $a3, $s0, 0x24
    addiu $t3, $s0, 0x2EC
    sw $t3, 0x10($sp)
    sw $a3, 0x28($sp)
    sw $a1, 0x2C($sp)
    jal SegmentCornerGet
     addiu $a2, $s0, 0x20
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal GroundHeight
     nop
    lh $a0, 0x2EC($s0)
    jal Sine
     sw $v0, 0x20($s0)
    sh $v0, 0x46($sp)
    lh $a0, 0x2EC($s0)
    jal Cosine
     nop
    lh $a1, 0x46($sp)
    sh $v0, 0x44($sp)
    li $a2, -0x1
    lui $a3, 0xFFDC                      # 0xFFDC0000
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $t0, 0x2C($sp)
    li $a2, -0x1
    lw $t5, 0x0($t0)
    lui $a3, 0xFFDC                      # 0xFFDC0000
    addu $t9, $v1, $t5
    sw $t9, 0x0($t0)
    lh $a1, 0x44($sp)
    jal __ll_mul
     sra $a0, $a1, 31
    move $a0, $v0
    move $a1, $v1
    li $a2, 0x0
    jal __ll_div
     li $a3, 0x1000
    lw $a3, 0x28($sp)
    move $a0, $s0
    lw $t3, 0x0($a3)
    move $a1, $zero
    addu $t7, $v1, $t3
    sw $t7, 0x0($a3)
    lw $t9, 0x2C($sp)
    lw $t3, 0x2FC($s0)
    lw $at, 0x0($t9)
    move $a2, $zero
    sw $at, 0x34($s0)
    lw $t2, 0x4($t9)
    nop
    sw $t2, 0x38($s0)
    lw $at, 0x8($t9)
    sw $zero, 0x40($s0)
    sw $at, 0x3C($s0)
    li $at, -0x401
    and $t4, $t3, $at
    sw $zero, 0x44($s0)
    sw $zero, 0x48($s0)
    sw $zero, 0x74($s0)
    sw $t4, 0x2FC($s0)
    jal RiderLeanIntoTurn
     sh $zero, 0x2EE($s0)
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
    jal RiderMotionOnce
     move $a0, $s0
    lhu $a0, 0x0($s0)
    jal CameraSetMode
     li $a1, 0x1
    lui $t5, 0x4                         # 0x00040000
    b 13f
     sw $t5, 0x60($s0)
12:
    lhu $t8, 0x0($s0)
    lw $t6, 0x2FC($s0)
    sll $t1, $t8, 2
    subu $t1, $t1, $t8
    lui $at, 0xFFF7                      # 0xFFF7FFFF
    sll $t1, $t1, 2
    ori $at, $at, 0xFFFF
    subu $t1, $t1, $t8
    sll $t1, $t1, 4
    lui $t9, %hi(first_view_fade)
    and $t7, $t6, $at
    sw $t7, 0x2FC($s0)
    addu $t9, $t9, $t1
    lh $t9, %lo(first_view_fade)($t9)
    move $a0, $s0
    bne $t9, $zero, 14f
     lw $ra, 0x24($sp)
    sh $zero, 0x300($s0)
    sh $zero, 0x302($s0)
    jal RiderMotionOnce
     sh $zero, 0x304($s0)
    sw $zero, 0x2FC($s0)
13:
    lw $ra, 0x24($sp)
14:
    lw $s0, 0x20($sp)
    jr $ra
     addiu $sp, $sp, 0x48
.section .rodata.RiderPutBackAhead_table, "a", @progbits
RiderPutBackAhead_table:
    .word 1b
    .word 3b
    .word 5b
    .word 8b
    .word 10b
    .word 12b
