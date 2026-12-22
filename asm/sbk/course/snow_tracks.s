# The marks a board leaves on the ground: two strips behind each other, laid
# from where the board's edge was to where it is. track_draw.c draws them.

.set noreorder
.set noat
.set nomacro

# @routine 8004DB60 GroundSprayKind
# WHAT IT DOES: Tells what kind of ground a number of the course's map stands for.
# HOW: Each course has its own table.
# Entry: the number. Exit: the kind, 4 when nothing is thrown up or marked.
.section .text.GroundSprayKind, "ax", @progbits
.globl GroundSprayKind
GroundSprayKind:
    lui $t6, %hi(course)
    lh $t6, %lo(course)($t6)
    lui $v1, %hi(course_ground_kinds)
    sll $t7, $t6, 2
    addu $v1, $v1, $t7
    lw $v1, %lo(course_ground_kinds)($v1)
    nop
    addu $t8, $v1, $a0
    lbu $v0, 0x0($t8)
    jr $ra
     nop

# @routine 8004DB8C SnowTrackUpdate
# WHAT IT DOES: Runs a track: hands its strips to the drawing for this frame
#   and frees it after five.
# HOW: The strips go on the list of their image, the shape picked by age. An
#   image past the fourth counts as the first.
# Entry: the track. Exit: nothing.
.section .text.SnowTrackUpdate, "ax", @progbits
.globl SnowTrackUpdate
SnowTrackUpdate:
    lui $t6, %hi(race_paused)
    lbu $t6, %lo(race_paused)($t6)
    addiu $sp, $sp, -0x18
    bne $t6, $zero, 1f
     sw $ra, 0x14($sp)
    lh $t7, 0x64($a0)
    li $at, 0x5
    addiu $t8, $t7, 0x1
    sh $t8, 0x64($a0)
    lh $t9, 0x64($a0)
    nop
    bne $t9, $at, 1f
     nop
    jal ObjectFree
     nop
    b 5f
     lw $ra, 0x14($sp)
1:
    lh $v0, 0x64($a0)
    move $v1, $zero
    bne $v0, $zero, 2f
     lui $t4, %hi(track_lists)
    addiu $t2, $v0, 0x1
    sh $t2, 0x64($a0)
2:
    lhu $t0, 0x10($a0)
    addiu $t4, $t4, %lo(track_lists)
    slti $at, $t0, 0x4
    bne $at, $zero, 3f
     move $v0, $a0
    move $t0, $zero
3:
    sll $t3, $t0, 2
    lui $t0, %hi(track_shapes)
    addiu $t0, $t0, %lo(track_shapes)
    addu $a3, $t3, $t4
    addiu $a1, $a0, 0x3C
    addiu $a2, $a0, 0x18
    li $t1, 0x2
4:
    lw $t5, 0x0($a3)
    addiu $v1, $v1, 0x1
    sw $t5, 0x3C($v0)
    sw $a1, 0x0($a3)
    lh $t7, 0x64($a0)
    lw $t6, 0x68($a0)
    addiu $a1, $a1, 0x14
    addu $t8, $t6, $t7
    lbu $t9, -0x1($t8)
    sw $a2, 0x40($v0)
    sll $t2, $t9, 4
    addu $t3, $t0, $t2
    addiu $a2, $a2, 0xC
    addiu $v0, $v0, 0x14
    bne $v1, $t1, 4b
     sw $t3, 0x30($v0)
    lw $ra, 0x14($sp)
5:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004DC6C SnowTrackInit
# WHAT IT DOES: Starts a track.
# HOW: Age 0, then its first frame at once.
# Entry: the track. Exit: nothing.
.section .text.SnowTrackInit, "ax", @progbits
.globl SnowTrackInit
SnowTrackInit:
    addiu $sp, $sp, -0x18
    sw $ra, 0x14($sp)
    sh $zero, 0x64($a0)
    jal SnowTrackUpdate
     sw $a0, 0x18($sp)
    lw $a0, 0x18($sp)
    lui $a1, %hi(SnowTrackUpdate)
    jal ObjectSetUpdate
     addiu $a1, $a1, %lo(SnowTrackUpdate)
    lw $ra, 0x14($sp)
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8004DCA0 SnowTrackMake
# WHAT IT DOES: Leaves a mark on the ground between the last place of a board's
#   edge and the present one.
# HOW: Takes the middle of the edge then and now. Below a distance of 1 nothing
#   is made; below 10 and below 6 the marks grow later. The two strips lie
#   at random places along the edge.
# Entry: the edge's two ends now, its two ends before, a number that is not
#   used, the ground's number. Exit: nothing.
.section .text.SnowTrackMake, "ax", @progbits
.globl SnowTrackMake
SnowTrackMake:
    addiu $sp, $sp, -0x98
    sw $s3, 0x20($sp)
    move $s3, $a0
    sw $ra, 0x2C($sp)
    sw $s4, 0x24($sp)
    sw $s1, 0x18($sp)
    sw $s0, 0x14($sp)
    lh $a0, 0xAE($sp)
    move $s0, $a2
    move $s1, $a3
    move $s4, $a1
    sw $s5, 0x28($sp)
    jal GroundSprayKind
     sw $s2, 0x1C($sp)
    sll $t6, $v0, 16
    sra $t7, $t6, 16
    li $at, 0x4
    beq $t7, $at, 19f
     sh $v0, 0x56($sp)
    lw $a1, 0x0($s4)
    lw $t8, 0x0($s3)
    lw $a2, 0x4($s4)
    lw $t4, 0x4($s3)
    subu $t9, $t8, $a1
    bgez $t9, 1f
     sra $t3, $t9, 1
    addiu $at, $t9, 0x1
    sra $t3, $at, 1
1:
    subu $t5, $t4, $a2
    lw $a3, 0x8($s4)
    lw $t7, 0x8($s3)
    addu $s2, $t3, $a1
    bgez $t5, 2f
     sra $t6, $t5, 1
    addiu $at, $t5, 0x1
    sra $t6, $at, 1
2:
    lw $t3, 0x0($s0)
    lw $v0, 0x0($s1)
    subu $t8, $t7, $a3
    subu $t4, $t3, $v0
    addu $t0, $t6, $a2
    bgez $t8, 3f
     sra $t9, $t8, 1
    addiu $at, $t8, 0x1
    sra $t9, $at, 1
3:
    lw $t6, 0x4($s0)
    lw $v1, 0x4($s1)
    lw $a0, 0x8($s1)
    addu $s5, $t9, $a3
    bgez $t4, 4f
     sra $t5, $t4, 1
    addiu $at, $t4, 0x1
    sra $t5, $at, 1
4:
    subu $t7, $t6, $v1
    lw $t9, 0x8($s0)
    addu $t1, $t5, $v0
    bgez $t7, 5f
     sra $t8, $t7, 1
    addiu $at, $t7, 0x1
    sra $t8, $at, 1
5:
    subu $t3, $t9, $a0
    addu $t2, $t8, $v1
    bgez $t3, 6f
     sra $t4, $t3, 1
    addiu $at, $t3, 0x1
    sra $t4, $at, 1
6:
    subu $a3, $t0, $t2
    sra $a2, $a3, 31
    addu $t5, $t4, $a0
    sw $t5, 0x70($sp)
    move $a0, $a2
    sw $a2, 0x30($sp)
    sw $a3, 0x34($sp)
    move $a1, $a3
    jal __ll_mul
     sw $t1, 0x68($sp)
    lw $t1, 0x68($sp)
    sw $v0, 0x40($sp)
    subu $a3, $s2, $t1
    sra $a2, $a3, 31
    sw $a2, 0x30($sp)
    move $a0, $a2
    sw $a3, 0x34($sp)
    move $a1, $a3
    jal __ll_mul
     sw $v1, 0x44($sp)
    lw $t3, 0x70($sp)
    sw $v0, 0x48($sp)
    subu $a3, $s5, $t3
    sra $a2, $a3, 31
    sw $a2, 0x30($sp)
    move $a0, $a2
    sw $a3, 0x34($sp)
    move $a1, $a3
    jal __ll_mul
     sw $v1, 0x4C($sp)
    lw $t5, 0x4C($sp)
    lw $t9, 0x44($sp)
    addu $t7, $v1, $t5
    sltu $at, $t7, $t5
    lw $t4, 0x48($sp)
    addu $t6, $at, $v0
    addu $t5, $t7, $t9
    lw $t8, 0x40($sp)
    sltu $at, $t5, $t9
    addu $t6, $t6, $t4
    addu $t4, $at, $t6
    addu $t4, $t4, $t8
    sw $t4, 0x30($sp)
    sw $t4, 0x80($sp)
    sw $t5, 0x34($sp)
    blez $t4, 19f
     sw $t5, 0x84($sp)
    slti $at, $t4, 0x2
    beq $at, $zero, 7f
     lui $a0, %hi(SnowTrackInit)
7:
    lh $a3, 0x56($sp)
    addiu $a0, $a0, %lo(SnowTrackInit)
    li $a1, 0x5
    jal ObjectMakeRawWithArg
     li $a2, 0x32
    beq $v0, $zero, 19f
     move $a0, $v0
    lui $t3, %hi(track_growth_fast)
    addiu $t3, $t3, %lo(track_growth_fast)
    sw $t3, 0x68($v0)
    lw $t6, 0x80($sp)
    move $s1, $zero
    slti $at, $t6, 0x65
    beq $at, $zero, 9f
     move $s0, $a0
    slti $at, $t6, 0x64
    bne $at, $zero, 8f
     lui $t8, %hi(track_growth_middle)
    b 10f
     lw $t4, 0x80($sp)
8:
    addiu $t8, $t8, %lo(track_growth_middle)
    sw $t8, 0x68($v0)
9:
    lw $t4, 0x80($sp)
10:
    li $s5, 0x2
    slti $at, $t4, 0x25
    beq $at, $zero, 12f
     li $s2, 0xF
    slti $at, $t4, 0x24
    bne $at, $zero, 11f
     lui $t9, %hi(track_growth_slow)
    b 12f
     nop
11:
    addiu $t9, $t9, %lo(track_growth_slow)
    sw $t9, 0x68($v0)
12:
    jal RandomDraw
     nop
    lw $a1, 0x0($s4)
    lw $t3, 0x0($s3)
    andi $a0, $v0, 0xF
    subu $t6, $t3, $a1
    multu $t6, $a0
    addiu $s1, $s1, 0x1
    addiu $s0, $s0, 0xC
    mflo $t7
    nop
    nop
    div $zero, $t7, $s2
    bne $s2, $zero, 13f
     nop
    break 7
13:
    li $at, -0x1
    bne $s2, $at, 14f
     lui $at, 0x8000                      # 0x80000000
    bne $t7, $at, 14f
     nop
    break 6
14:
    mflo $t8
    addu $t4, $t8, $a1
    sw $t4, 0xC($s0)
    lw $t5, 0x4($s3)
    lw $a2, 0x4($s4)
    nop
    subu $t9, $t5, $a2
    multu $t9, $a0
    mflo $t3
    nop
    nop
    div $zero, $t3, $s2
    bne $s2, $zero, 15f
     nop
    break 7
15:
    li $at, -0x1
    bne $s2, $at, 16f
     lui $at, 0x8000                      # 0x80000000
    bne $t3, $at, 16f
     nop
    break 6
16:
    mflo $t6
    addu $t7, $t6, $a2
    sw $t7, 0x10($s0)
    lw $t8, 0x8($s3)
    lw $a3, 0x8($s4)
    nop
    subu $t4, $t8, $a3
    multu $t4, $a0
    mflo $t5
    nop
    nop
    div $zero, $t5, $s2
    bne $s2, $zero, 17f
     nop
    break 7
17:
    li $at, -0x1
    bne $s2, $at, 18f
     lui $at, 0x8000                      # 0x80000000
    bne $t5, $at, 18f
     nop
    break 6
18:
    mflo $t9
    addu $t3, $t9, $a3
    bne $s1, $s5, 12b
     sw $t3, 0x14($s0)
19:
    lw $ra, 0x2C($sp)
    lw $s0, 0x14($sp)
    lw $s1, 0x18($sp)
    lw $s2, 0x1C($sp)
    lw $s3, 0x20($sp)
    lw $s4, 0x24($sp)
    lw $s5, 0x28($sp)
    jr $ra
     addiu $sp, $sp, 0x98
