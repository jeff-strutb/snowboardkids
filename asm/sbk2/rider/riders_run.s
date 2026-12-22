# One frame of every rider of the race: the order they take their turns in,
# their input and top speed, the blows they have taken, and how they start.

.set noreorder
.set noat
.set nomacro

# @routine 820B0334 RidersRun
# WHAT IT DOES: Runs all riders of the race for a frame.
# HOW: Not while the race is paused. The rider nearest to the end of the lap goes first; only those on the last piece of the
#   course are measured, the others count as far off. Each goes to the routine of its kind, a boss to the one its course brings.
# Entry: nothing. Exit: nothing.
.section .text.RidersRun, "ax", @progbits
.globl RidersRun
RidersRun:
    addiu $sp, $sp, -0x68
    sw $ra, 0x64($sp)
    sw $s6, 0x60($sp)
    sw $s5, 0x5C($sp)
    sw $s4, 0x58($sp)
    sw $s3, 0x54($sp)
    sw $s2, 0x50($sp)
    sw $s1, 0x4C($sp)
    jal SceneMemory
     sw $s0, 0x48($sp)
    addu $s3, $v0, $zero
    lbu $v1, 0x63($s3)
    li $v0, 0x2
    beql $v1, $v0, 1f
     sb $zero, 0x63($s3)
1:
    lbu $v0, 0x76($s3)
    bne $v0, $zero, 19f
     nop
    lbu $a0, 0x5C($s3)
    jal CourseFactsFind
     sw $zero, 0x2C($s3)
    lbu $v1, 0x5E($s3)
    addu $s0, $zero, $zero
    blez $v1, 4f
     addu $s4, $v0, $zero
    lui $s5, 0x7FFF                      # 0x7FFFFFFF
    ori $s5, $s5, 0xFFFF
    addiu $s2, $sp, 0x10
    addu $s1, $zero, $zero
2:
    sw $s5, 0x0($s2)
    lw $v0, 0x10($s3)
    addu $v0, $s1, $v0
    lhu $a1, 0xB94($v0)
    jal GroundCellNumber
     addiu $a0, $s3, 0x30
    sll $v0, $v0, 16
    bnel $v0, $zero, 3f
     addiu $s2, $s2, 0x4
    lw $v0, 0x10($s3)
    lw $a0, 0x0($s4)
    lw $a1, 0x4($s4)
    addu $v0, $s1, $v0
    lw $v1, 0x434($v0)
    lw $v0, 0x43C($v0)
    subu $a0, $v1, $a0
    jal LengthFlat
     subu $a1, $v0, $a1
    sw $v0, 0x0($s2)
    addiu $s2, $s2, 0x4
3:
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 2b
     addiu $s1, $s1, 0xBE8
4:
    lbu $v0, 0x5E($s3)
    blez $v0, 6f
     addu $s0, $zero, $zero
    addiu $v1, $sp, 0x20
5:
    sb $s0, 0x0($v1)
    lbu $v0, 0x5E($s3)
    addiu $s0, $s0, 0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 5b
     addiu $v1, $v1, 0x1
6:
    lbu $v1, 0x5E($s3)
    addiu $v0, $v1, -0x1
    blez $v0, 11f
     addu $s0, $zero, $zero
    addiu $t3, $sp, 0x20
    addiu $t2, $sp, 0x10
    addu $t1, $t2, $zero
7:
    addu $s1, $s0, $zero
    slt $v0, $s1, $v1
    beq $v0, $zero, 10f
     sll $v0, $s1, 2
    addu $t0, $t1, $zero
    addu $a1, $t3, $s1
    addu $a3, $a1, $zero
    addu $a2, $v0, $t2
8:
    lw $a0, 0x0($t0)
    lw $v1, 0x0($a2)
    slt $v0, $v1, $a0
    beql $v0, $zero, 9f
     addiu $a1, $a1, 0x1
    sw $v1, 0x0($t0)
    sw $a0, 0x0($a2)
    lbu $v0, 0x0($a1)
    lbu $v1, 0x0($a3)
    sb $v0, 0x0($a3)
    sb $v1, 0x0($a1)
    addiu $a1, $a1, 0x1
9:
    lbu $v0, 0x5E($s3)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 8b
     addiu $a2, $a2, 0x4
10:
    lbu $v1, 0x5E($s3)
    addiu $s0, $s0, 0x1
    addiu $v0, $v1, -0x1
    slt $v0, $s0, $v0
    bne $v0, $zero, 7b
     addiu $t1, $t1, 0x4
11:
    lbu $v0, 0x5E($s3)
    blez $v0, 19f
     addu $s1, $zero, $zero
    li $s6, 0x1
    li $s5, 0x2
    li $s4, 0x3
    addiu $s2, $sp, 0x20
12:
    lbu $s0, 0x0($s2)
    lw $a0, 0x10($s3)
    sll $v1, $s0, 1
    addu $v1, $v1, $s0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $a0, $v0, $a0
    lbu $v1, 0xBD9($a0)
    beq $v1, $s6, 15f
     slti $v0, $v1, 0x2
    beq $v0, $zero, 13f
     nop
    beq $v1, $zero, 14f
     nop
    j 18f
     nop
13:
    beq $v1, $s5, 16f
     nop
    beq $v1, $s4, 17f
     nop
    j 18f
     nop
14:
    jal RiderRun
     nop
    j 18f
     nop
15:
    jal CourseBossRun
     nop
    j 18f
     nop
16:
    jal CourseBossRun
     nop
    j 18f
     nop
17:
    jal CourseBossRun
     nop
18:
    lbu $v0, 0x5E($s3)
    addiu $s1, $s1, 0x1
    slt $v0, $s1, $v0
    bne $v0, $zero, 12b
     addiu $s2, $s2, 0x1
19:
    lw $ra, 0x64($sp)
    lw $s6, 0x60($sp)
    lw $s5, 0x5C($sp)
    lw $s4, 0x58($sp)
    lw $s3, 0x54($sp)
    lw $s2, 0x50($sp)
    lw $s1, 0x4C($sp)
    lw $s0, 0x48($sp)
    jr $ra
     addiu $sp, $sp, 0x68

# @routine 820B05B8 RiderRun
# WHAT IT DOES: Runs one rider for a frame.
# HOW: Takes the speed from the place it had a frame ago. Reads the controller, or a demo's input, or writes one. Works out the top
#   speed: the rider's own, less for a weak computer rider, more behind the first or far behind the one ahead, half when so marked, more on
#   a boost, a quarter less for each hit it still feels; the speed limit follows it slowly. A blow puts it into the hurt state. The
#   ground may give or take coins. Then the state's routines run until one is content, and the turns are put together for the body.
# Entry: the rider. Exit: nothing.
# @table 820BB020 RiderRun_table
.section .text.RiderRun, "ax", @progbits
.globl RiderRun
RiderRun:
    addiu $sp, $sp, -0x80
    sw $s3, 0x74($sp)
    addu $s3, $a0, $zero
    sw $ra, 0x78($sp)
    sw $s2, 0x70($sp)
    sw $s1, 0x6C($sp)
    jal SceneMemory
     sw $s0, 0x68($sp)
    addiu $a0, $s3, 0x440
    addiu $a1, $s3, 0x434
    lw $v1, 0x434($s3)
    lw $t1, 0x440($s3)
    lw $a3, 0x438($s3)
    lw $t2, 0x444($s3)
    lw $t0, 0x43C($s3)
    lw $t3, 0x448($s3)
    li $a2, 0xC
    addu $s1, $v0, $zero
    subu $v1, $v1, $t1
    subu $a3, $a3, $t2
    subu $t0, $t0, $t3
    sw $v1, 0x44C($s3)
    sw $a3, 0x450($s3)
    jal memcpy
     sw $t0, 0x454($s3)
    lbu $v0, 0xBDA($s3)
    bne $v0, $zero, 12f
     nop
    lbu $v0, 0xB7A($s3)
    lbu $v1, 0xB7B($s3)
    lhu $a0, 0xB7C($s3)
    lbu $a1, 0xBE3($s3)
    sb $v0, 0xB80($s3)
    li $v0, 0x1
    sb $v1, 0xB81($s3)
    beq $a1, $v0, 5f
     sh $a0, 0xB82($s3)
    slti $v0, $a1, 0x2
    beql $v0, $zero, 1f
     li $v0, 0x2
    beq $a1, $zero, 2f
     nop
    j 11f
     nop
1:
    beq $a1, $v0, 6f
     nop
    j 11f
     nop
2:
    lbu $v0, 0xBB8($s3)
    lui $at, %hi(pads_stick_x)
    addu $at, $at, $v0
    lb $v0, %lo(pads_stick_x)($at)
    bltzl $v0, 3f
     addiu $v0, $v0, 0x3
3:
    lbu $v1, 0xBB8($s3)
    sra $v0, $v0, 2
    sb $v0, 0xB7A($s3)
    lui $at, %hi(pads_stick_y)
    addu $at, $at, $v1
    lb $v1, %lo(pads_stick_y)($at)
    bltzl $v1, 4f
     addiu $v1, $v1, 0x3
4:
    lbu $v0, 0xBB8($s3)
    sra $v1, $v1, 2
    sb $v1, 0xB7B($s3)
    sll $v0, $v0, 2
    lui $v1, %hi(pads_held)
    addu $v1, $v1, $v0
    lw $v1, %lo(pads_held)($v1)
    lw $v0, 0xB84($s3)
    sh $v1, 0xB7C($s3)
    lui $v1, 0x8                         # 0x00080000
    and $v0, $v0, $v1
    beq $v0, $zero, 11f
     nop
    sh $zero, 0xB7C($s3)
    sb $zero, 0xB7A($s3)
    j 11f
     sb $zero, 0xB7B($s3)
5:
    lbu $v0, 0x79($s1)
    bne $v0, $zero, 11f
     nop
    lbu $v0, 0xBE4($s3)
    lhu $a0, 0xBA8($s3)
    sll $v0, $v0, 1
    lui $at, %hi(replay_lengths)
    addu $at, $at, $v0
    lh $v0, %lo(replay_lengths)($at)
    slt $v0, $a0, $v0
    beq $v0, $zero, 9f
     sll $v0, $a0, 2
    lw $v1, 0x2C($s3)
    addu $v0, $v0, $v1
    lbu $v1, 0x0($v0)
    lhu $v0, 0xBA8($s3)
    lw $a0, 0x2C($s3)
    sll $v0, $v0, 2
    addu $v0, $v0, $a0
    sb $v1, 0xB7A($s3)
    lhu $v1, 0xBA8($s3)
    lw $a0, 0x2C($s3)
    lbu $v0, 0x1($v0)
    sll $v1, $v1, 2
    addu $v1, $v1, $a0
    sb $v0, 0xB7B($s3)
    lhu $v0, 0xBA8($s3)
    lhu $v1, 0x2($v1)
    addiu $v0, $v0, 0x1
    sh $v0, 0xBA8($s3)
    j 11f
     sh $v1, 0xB7C($s3)
6:
    lbu $v0, 0x79($s1)
    bne $v0, $zero, 11f
     nop
    lbu $v0, 0xBE4($s3)
    lhu $a1, 0xBA8($s3)
    sll $v0, $v0, 1
    lui $at, %hi(replay_lengths)
    addu $at, $at, $v0
    lh $v0, %lo(replay_lengths)($at)
    slt $v0, $a1, $v0
    beql $v0, $zero, 10f
     sb $zero, 0xB7A($s3)
    lbu $v0, 0xBB8($s3)
    lw $v1, 0x2C($s3)
    lui $a0, %hi(pads_stick_x)
    addu $a0, $a0, $v0
    lb $a0, %lo(pads_stick_x)($a0)
    sll $v0, $a1, 2
    bgez $a0, 7f
     addu $v1, $v0, $v1
    addiu $a0, $a0, 0x3
7:
    srl $v0, $a0, 2
    sb $v0, 0x0($v1)
    lbu $v1, 0xBB8($s3)
    sb $v0, 0xB7A($s3)
    lhu $v0, 0xBA8($s3)
    lw $a0, 0x2C($s3)
    lui $at, %hi(pads_stick_y)
    addu $at, $at, $v1
    lb $v1, %lo(pads_stick_y)($at)
    sll $v0, $v0, 2
    bgez $v1, 8f
     addu $a0, $v0, $a0
    addiu $v1, $v1, 0x3
8:
    srl $v0, $v1, 2
    sb $v0, 0x1($a0)
    sb $v0, 0xB7B($s3)
    lbu $v0, 0xBB8($s3)
    lhu $v1, 0xBA8($s3)
    lw $a1, 0x2C($s3)
    sll $v0, $v0, 2
    lui $a0, %hi(pads_held+0x2)
    addu $a0, $a0, $v0
    lhu $a0, %lo(pads_held+0x2)($a0)
    sll $v1, $v1, 2
    addu $v1, $v1, $a1
    sh $a0, 0x2($v1)
    lhu $v0, 0xBA8($s3)
    sh $a0, 0xB7C($s3)
    addiu $v0, $v0, 0x1
    j 11f
     sh $v0, 0xBA8($s3)
9:
    sb $zero, 0xB7A($s3)
10:
    sb $zero, 0xB7B($s3)
    sh $zero, 0xB7C($s3)
11:
    lhu $v0, 0xB82($s3)
    lhu $v1, 0xB7C($s3)
    nor $v0, $zero, $v0
    and $v1, $v1, $v0
    sh $v1, 0xB7E($s3)
12:
    lbu $v0, 0xBC2($s3)
    beq $v0, $zero, 13f
     addiu $v0, $v0, -0x1
    sb $v0, 0xBC2($s3)
13:
    lw $v0, 0xAB4($s3)
    lbu $v1, 0xBD1($s3)
    beq $v1, $zero, 14f
     sw $v0, 0xAB8($s3)
    li $v0, 0x3000
    sw $v0, 0xAB8($s3)
14:
    lw $a0, 0xAA0($s3)
    lbu $v0, 0xBDA($s3)
    beq $v0, $zero, 15f
     sw $a0, 0xAA4($s3)
    lbu $v1, 0xBDD($s3)
    sll $v0, $v1, 4
    addu $v0, $v0, $v1
    sll $v0, $v0, 2
    lui $v1, %hi(use_odds)
    addu $v1, $v1, $v0
    lbu $v1, %lo(use_odds)($v1)
    sll $v0, $v1, 8
    addu $v0, $v0, $v1
    sll $v0, $v0, 1
    subu $v0, $a0, $v0
    sw $v0, 0xAA4($s3)
15:
    lbu $v0, 0xBC4($s3)
    lw $a2, 0xAAC($s3)
    sll $v0, $v0, 2
    lui $a3, %hi(place_speed_gains)
    addu $a3, $a3, $v0
    lw $a3, %lo(place_speed_gains)($a3)
    lbu $v0, 0x64($s1)
    lbu $a0, 0x74($s1)
    lw $a1, 0x10($s1)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lbu $v1, 0xBC5($v0)
    lh $v0, 0xB98($v0)
    lbu $a1, 0xBC5($s3)
    subu $v1, $a0, $v1
    sll $v1, $v1, 13
    addu $v1, $v1, $v0
    lh $v0, 0xB98($s3)
    subu $a0, $a0, $a1
    sll $a0, $a0, 13
    addu $t0, $a0, $v0
    subu $v0, $t0, $v1
    slti $v0, $v0, 0x3A9
    bne $v0, $zero, 16f
     subu $a3, $a3, $a2
    ori $v0, $zero, 0x8000
    addu $a3, $a3, $v0
16:
    lw $v1, 0xB84($s3)
    lui $v0, 0xFEFF                      # 0xFEFFFFFF
    ori $v0, $v0, 0xFFFF
    and $a2, $v1, $v0
    sw $a2, 0xB84($s3)
    lbu $v0, 0x5E($s1)
    lbu $v1, 0xBC4($s3)
    addiu $v0, $v0, -0x1
    bnel $v1, $v0, 18f
     slti $v0, $a3, 0x101
    beq $v1, $zero, 17f
     addu $v0, $s1, $v1
    lbu $v0, 0x63($v0)
    lbu $a0, 0x74($s1)
    lw $a1, 0x10($s1)
    sll $v1, $v0, 1
    addu $v1, $v1, $v0
    sll $v0, $v1, 7
    subu $v0, $v0, $v1
    sll $v0, $v0, 3
    addu $v0, $v0, $a1
    lbu $v1, 0xBC5($v0)
    lh $v0, 0xB98($v0)
    subu $a0, $a0, $v1
    sll $a0, $a0, 13
    addu $v1, $a0, $v0
    subu $v0, $t0, $v1
    slti $v0, $v0, 0x751
    bne $v0, $zero, 18f
     slti $v0, $a3, 0x101
    lui $v0, 0x100                       # 0x01000000
    or $v0, $a2, $v0
    sw $v0, 0xB84($s3)
17:
    slti $v0, $a3, 0x101
18:
    beql $v0, $zero, 19f
     li $a3, 0x100
19:
    slti $v0, $a3, -0x80
    bnel $v0, $zero, 20f
     li $a3, -0x80
20:
    lw $v0, 0xAAC($s3)
    lw $a0, 0xAA4($s3)
    lw $v1, 0xB84($s3)
.globl player_count_data_end
player_count_data_end:
    addu $v0, $v0, $a3
    addu $a0, $a0, $v0
    andi $v1, $v1, 0x10
    sw $v0, 0xAAC($s3)
    beq $v1, $zero, 21f
     sw $a0, 0xAA4($s3)
    srl $v0, $a0, 31
    addu $v0, $a0, $v0
    sra $v0, $v0, 1
    sw $v0, 0xAA4($s3)
21:
    lbu $v1, 0xBD0($s3)
    beq $v1, $zero, 24f
     nop
    beq $v1, $zero, 24f
     slti $v0, $v1, 0x3
    beq $v0, $zero, 22f
     slti $v0, $v1, 0x9
    lw $v0, 0xAA4($s3)
    j 23f
     lui $v1, 0x2                         # 0x00020000
22:
    beq $v0, $zero, 24f
     slti $v0, $v1, 0x5
    bne $v0, $zero, 24f
     lui $v1, 0x10                        # 0x00100000
    lw $v0, 0xAA4($s3)
23:
    addu $v0, $v0, $v1
    sw $v0, 0xAA4($s3)
24:
    lw $v0, 0xAA4($s3)
    lui $v1, 0x18                        # 0x00180000
    slt $v0, $v1, $v0
    bnel $v0, $zero, 25f
     sw $v1, 0xAA4($s3)
25:
    lw $v0, 0xAA4($s3)
    bltzl $v0, 26f
     sw $zero, 0xAA4($s3)
26:
    lbu $v0, 0xBCF($s3)
    blez $v0, 28f
     addu $a0, $zero, $zero
    addu $a1, $v0, $zero
27:
    lw $v0, 0xAA4($s3)
    addiu $a0, $a0, 0x1
    sra $v1, $v0, 2
    subu $v0, $v0, $v1
    sw $v0, 0xAA4($s3)
    slt $v0, $a0, $a1
    bne $v0, $zero, 27b
     nop
28:
    lw $v0, 0xAA4($s3)
    lw $v1, 0xAA8($s3)
    subu $a3, $v0, $v1
    slti $v0, $a3, 0x1001
    beql $v0, $zero, 29f
     li $a3, 0x1000
29:
    slti $v0, $a3, -0x600
    bnel $v0, $zero, 30f
     li $a3, -0x600
30:
    lbu $v0, 0xBD0($s3)
    addu $a3, $v1, $a3
    sltiu $v0, $v0, 0x5
    bne $v0, $zero, 31f
     sw $a3, 0xAA8($s3)
    lw $v1, 0xAA4($s3)
    slt $v0, $a3, $v1
    bnel $v0, $zero, 31f
     sw $v1, 0xAA8($s3)
31:
    lbu $v1, 0xBBD($s3)
    li $v0, 0x3
    beql $v1, $v0, 49f
     sh $zero, 0xB9A($s3)
    lh $v0, 0xAC2($s3)
    beq $v0, $zero, 50f
     li $v1, 0x2
    lhu $v0, 0xAC2($s3)
    sb $v1, 0xBBD($s3)
    sh $zero, 0xB9A($s3)
    sh $zero, 0xBA6($s3)
    addiu $v0, $v0, -0x1
    sll $v0, $v0, 16
    sra $v1, $v0, 16
    sltiu $v0, $v1, 0x64
    beq $v0, $zero, 48f
     sh $zero, 0xBA4($s3)
    sll $v0, $v1, 2
    lui $at, %hi(RiderRun_table)
    addu $at, $at, $v0
    lw $v0, %lo(RiderRun_table)($at)
    jr $v0
     nop
32:
    sb $zero, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x1
33:
    li $v0, 0x1
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x1
34:
    li $v0, 0x2
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x2
35:
    lw $a0, 0xAC8($s3)
    jal DirectionOfLine
     lw $a1, 0xAD0($s3)
    sll $v0, $v0, 16
    sra $a1, $v0, 16
    lw $a0, 0x48($s1)
    addiu $s0, $sp, 0x50
    addu $a2, $s0, $zero
    jal PointTurnY
     addiu $a0, $a0, 0xE4
    lw $v0, 0x50($sp)
    lw $v1, 0x434($s3)
    addu $v0, $v0, $v1
    sw $v0, 0x50($sp)
    lw $v0, 0x58($sp)
    lw $v1, 0x43C($s3)
    addu $v0, $v0, $v1
    sw $v0, 0x58($sp)
    lw $v0, 0x438($s3)
    addu $a0, $s0, $zero
    lui $v1, 0x10                        # 0x00100000
    addu $v0, $v0, $v1
    jal ShotEndPuffMake
     sw $v0, 0x54($sp)
    addiu $a0, $s3, 0x434
    jal SoundAt
     li $a1, 0xD
36:
    li $v0, 0x5
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x3
37:
    li $v0, 0x6
    sb $v0, 0xBBE($s3)
    jal VoiceTwelfth
     addu $a0, $s3, $zero
    j 48f
     nop
38:
    li $v0, 0x7
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x2
39:
    li $v0, 0x9
    j 48f
     sb $v0, 0xBBE($s3)
40:
    li $v0, 0xE
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x3
41:
    li $v0, 0xF
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x3
42:
    li $v0, 0x11
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x3
43:
    li $v0, 0x12
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    j 45f
     li $a1, 0x3
44:
    li $v0, 0x13
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    li $a1, 0x5
45:
    jal RumbleStart
     nop
    jal VoiceOneOfTwo
     addu $a0, $s3, $zero
    j 48f
     nop
46:
    li $v0, 0x15
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    jal RumbleStart
     li $a1, 0x6
    jal VoiceEleventh
     addu $a0, $s3, $zero
    j 48f
     nop
47:
    li $v0, 0x16
    sb $v0, 0xBBE($s3)
    addu $a0, $s3, $zero
    jal RumbleStart
     li $a1, 0x2
    jal VoiceTenth
     addu $a0, $s3, $zero
48:
    lw $v0, 0xB84($s3)
    lui $v1, 0xFFFF                      # 0xFFFF2FFF
    ori $v1, $v1, 0x2FFF
    sb $zero, 0xBBF($s3)
    sb $zero, 0xBC0($s3)
    and $v0, $v0, $v1
    j 50f
     sw $v0, 0xB84($s3)
49:
    sh $zero, 0xBA6($s3)
50:
    lhu $a0, 0xBA4($s3)
    beq $a0, $zero, 51f
     sh $zero, 0xAC2($s3)
    lbu $v1, 0xBBB($s3)
    addiu $a1, $a0, -0x1
    li $v0, 0xF
    bne $v1, $v0, 51f
     sh $a1, 0xBA4($s3)
    andi $v0, $a1, 0xFFFF
    sltiu $v0, $v0, 0xB
    bnel $v0, $zero, 51f
     sh $a0, 0xBA4($s3)
51:
    lbu $v0, 0x79($s1)
    bne $v0, $zero, 53f
     nop
    lui $v0, %hi(frame_counter)
    lhu $v0, %lo(frame_counter)($v0)
    andi $v0, $v0, 0x3
    bne $v0, $zero, 53f
     li $v0, 0xE
    lbu $v1, 0xBBB($s3)
    bne $v1, $v0, 52f
     li $v0, 0xD
    addu $a0, $s3, $zero
    jal PurseAddCoins
     li $a1, 0x1
    lbu $v1, 0xBBB($s3)
    li $v0, 0xD
52:
    bne $v1, $v0, 53f
     addu $a0, $s3, $zero
    jal PurseAddCoins
     li $a1, -0x1
53:
    lw $v0, 0xB84($s3)
    lui $v1, 0xFFFE                      # 0xFFFEF7FF
    ori $v1, $v1, 0xF7FF
    and $v1, $v0, $v1
    andi $v0, $v0, 0x1
    beq $v0, $zero, 54f
     sw $v1, 0xB84($s3)
    lui $v0, 0x1                         # 0x00010000
    or $v0, $v1, $v0
    sw $v0, 0xB84($s3)
54:
    lbu $v0, 0xBE7($s3)
    beq $v0, $zero, 55f
     addiu $v0, $v0, -0x1
    j 58f
     sb $v0, 0xBE7($s3)
55:
    lbu $v0, 0xBCF($s3)
    beq $v0, $zero, 56f
     li $a1, 0x2
    j 57f
     addu $a0, $s3, $zero
56:
    addu $a0, $s3, $zero
    addu $a1, $zero, $zero
57:
    jal RiderFaceSet
     addu $a2, $zero, $zero
58:
    lui $s0, %hi(rider_states)
    addiu $s0, $s0, %lo(rider_states)
59:
    lbu $v0, 0xBBD($s3)
    sll $v0, $v0, 2
    addu $v0, $v0, $s0
    lw $v0, 0x0($v0)
    jalr $v0
     addu $a0, $s3, $zero
    bne $v0, $zero, 59b
     lui $v1, 0xFFFD                      # 0xFFFDFFFF
    ori $v1, $v1, 0xFFFF
    lhu $a1, 0xA92($s3)
    lw $v0, 0xB84($s3)
    addiu $s2, $s3, 0x9B0
    addu $a0, $s2, $zero
    sb $zero, 0xBDE($s3)
    and $v0, $v0, $v1
    jal TurnZ
     sw $v0, 0xB84($s3)
    lhu $a1, 0xA8E($s3)
    lhu $a2, 0xA90($s3)
    addiu $s0, $s3, 0x990
    jal TurnXY
     addu $a0, $s0, $zero
    lhu $a1, 0xA94($s3)
    addiu $s1, $s3, 0x970
    jal TurnY
     addu $a0, $s1, $zero
    addu $a0, $s2, $zero
    addu $a1, $s0, $zero
    jal XformJoin
     addiu $a2, $sp, 0x10
    addiu $a0, $sp, 0x10
    addu $a1, $s1, $zero
    addiu $s0, $sp, 0x30
    jal XformJoin
     addu $a2, $s0, $zero
    lw $v0, 0x44($sp)
    lw $v1, 0x984($s3)
    subu $v0, $v0, $v1
    sw $v0, 0x44($sp)
    lw $v0, 0x48($sp)
    lw $v1, 0x988($s3)
    lui $a0, %hi(rider_middle)
    addiu $a0, $a0, %lo(rider_middle)
    addu $a1, $s0, $zero
    subu $v0, $v0, $v1
    sw $v0, 0x48($sp)
    lw $v0, 0x4C($sp)
    lw $v1, 0x98C($s3)
    addiu $s0, $s3, 0xAD4
    addu $a2, $s0, $zero
    subu $v0, $v0, $v1
    jal PointThroughXform
     sw $v0, 0x4C($sp)
    addiu $a0, $s3, 0xB58
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0xC
    addiu $a0, $s3, 0xB50
    addiu $v0, $s3, 0x434
    jal TouchAddTarget
     sw $v0, 0xB54($s3)
    lw $ra, 0x78($sp)
    lw $s3, 0x74($sp)
    lw $s2, 0x70($sp)
    lw $s1, 0x6C($sp)
    lw $s0, 0x68($sp)
    jr $ra
     addiu $sp, $sp, 0x80
.section .rodata.RiderRun_table, "a", @progbits
RiderRun_table:
    .word 32b
    .word 33b
    .word 34b
    .word 38b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 35b
    .word 36b
    .word 43b
    .word 40b
    .word 41b
    .word 46b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 42b
    .word 44b
    .word 47b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 37b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 48b
    .word 39b

# @routine 820B0F14 RiderInit
# WHAT IT DOES: Puts a rider at the start.
# HOW: The first state of all. Finds the place on the course, a little past the start's corner and across it by the rider's number (in the
#   middle when alone), stands the rider on the ground there, facing down the course. Puts the model's parts together, the last of them hidden, and
#   starts the motions. Gives a person's rider a camera and a display, a computer rider the plan of the course. The lesson
#   of the shooting game and the intro hand out weapons. Goes on to waiting for the signal.
# Entry: the rider. Exit: 1, run the new state at once.
.section .text.RiderInit, "ax", @progbits
.globl RiderInit
RiderInit:
    addiu $sp, $sp, -0x58
    sw $s2, 0x40($sp)
    addu $s2, $a0, $zero
    sw $ra, 0x54($sp)
    sw $s6, 0x50($sp)
    sw $s5, 0x4C($sp)
    sw $s4, 0x48($sp)
    sw $s3, 0x44($sp)
    sw $s1, 0x3C($sp)
    jal SceneMemory
     sw $s0, 0x38($sp)
    addiu $s1, $s2, 0x970
    addu $a0, $s1, $zero
    lui $s0, %hi(identity_matrix)
    addiu $s0, $s0, %lo(identity_matrix)
    addu $a1, $s0, $zero
    li $a2, 0x20
    jal memcpy
     addu $s4, $v0, $zero
    lhu $a1, 0xA94($s2)
    jal TurnY
     addu $a0, $s1, $zero
    addiu $a0, $s2, 0x990
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    addiu $a0, $s2, 0x9B0
    addu $a1, $s0, $zero
    jal memcpy
     li $a2, 0x20
    lbu $v0, 0xBB8($s2)
    sll $v0, $v0, 2
    lui $at, %hi(start_places_x)
    addu $at, $at, $v0
    lw $v0, %lo(start_places_x)($at)
    sw $v0, 0x434($s2)
    lbu $v1, 0x5E($s4)
    li $v0, 0x1
    beql $v1, $v0, 1f
     sw $zero, 0x434($s2)
1:
    addiu $s1, $s4, 0x30
    addu $a0, $s1, $zero
    addu $a1, $zero, $zero
    addiu $a2, $sp, 0x10
    jal GroundCellEnds
     addiu $a3, $sp, 0x20
    addu $a0, $s2, $zero
.globl credits_data_end
credits_data_end:
    addu $a1, $s1, $zero
    addu $a2, $zero, $zero
    addiu $s0, $s2, 0x434
    addu $a3, $s0, $zero
    addu $s3, $zero, $zero
    li $s6, 0x10
    lw $v0, 0x18($sp)
    lui $s5, %hi(empty_model)
    addiu $s5, $s5, %lo(empty_model)
    lui $v1, 0x20                        # 0x00200000
    addu $v0, $v0, $v1
    jal GroundFindCell
     sw $v0, 0x43C($s2)
    addu $a0, $s1, $zero
    andi $a1, $v0, 0xFFFF
    addu $a2, $s0, $zero
    lui $a3, 0x10                        # 0x00100000
    jal GroundHeightGet
     sh $v0, 0xB94($s2)
    addiu $a0, $s2, 0x440
    addu $a1, $s0, $zero
    li $a2, 0xC
    jal memcpy
     sw $v0, 0x438($s2)
    lw $v1, 0xB84($s2)
    addu $s0, $s2, $zero
    addu $a0, $s2, $zero
    li $v0, 0x1000
    sw $zero, 0x44C($s2)
    sw $zero, 0x450($s2)
    sw $zero, 0x454($s2)
    sh $v0, 0xA94($s2)
    ori $v1, $v1, 0x1
    jal RiderSetStats
     sw $v1, 0xB84($s2)
2:
    addiu $a0, $s0, 0x38
    lui $a1, %hi(identity_matrix)
    addiu $a1, $a1, %lo(identity_matrix)
    li $a2, 0x20
    jal memcpy
     sll $s1, $s3, 4
    beq $s3, $s6, 3f
     nop
    lw $v0, 0x4($s2)
    sw $v0, 0x5C($s0)
    lw $v0, 0x8($s2)
    sw $zero, 0x64($s0)
    sw $v0, 0x60($s0)
    lbu $a0, 0xBB9($s2)
    jal RiderListsFind
     lbu $a1, 0xBBA($s2)
    addu $v0, $v0, $s1
    j 4f
     sw $v0, 0x58($s0)
3:
    lw $v0, 0xC($s2)
    lw $v1, 0x10($s2)
    lw $a0, 0x14($s2)
    sw $s5, 0x418($s2)
    sw $v0, 0x41C($s2)
    sw $v1, 0x420($s2)
    sw $a0, 0x424($s2)
4:
    addiu $s3, $s3, 0x1
    slti $v0, $s3, 0x11
    bne $v0, $zero, 2b
     addiu $s0, $s0, 0x3C
    sh $zero, 0xA8C($s2)
    lw $a0, 0x0($s2)
    addu $a1, $zero, $zero
    jal MotionBoneCount
     addu $s3, $zero, $zero
    sb $v0, 0xBB7($s2)
    andi $v0, $v0, 0xFF
    blez $v0, 6f
     addiu $a0, $s2, 0xB58
    li $s0, 0x488
5:
    lw $a0, 0x0($s2)
    lh $a1, 0xA8C($s2)
    sll $a2, $s3, 16
    sra $a2, $a2, 16
    jal BoneMotionStart
     addu $a3, $s2, $s0
    lbu $v0, 0xBB7($s2)
    addiu $s3, $s3, 0x1
    slt $v0, $s3, $v0
    bne $v0, $zero, 5b
     addiu $s0, $s0, 0x48
    addiu $a0, $s2, 0xB58
6:
    addiu $a1, $s2, 0xAD4
    li $a2, 0xC
    li $v0, 0x1
    sb $v0, 0xBBD($s2)
    li $v0, 0x5
    sb $v0, 0xBBE($s2)
    lui $v0, 0xA                         # 0x000A0000
    sw $zero, 0xAD4($s2)
    sw $v0, 0xAD8($s2)
    sw $zero, 0xADC($s2)
    jal memcpy
     sw $v0, 0xAE0($s2)
    lw $v0, 0xAE0($s2)
    lbu $v1, 0xBB8($s2)
    lbu $a0, 0xBC7($s2)
    sw $v0, 0xB64($s2)
    bne $a0, $zero, 9f
     sb $v1, 0xB68($s2)
    lbu $v1, 0x7A($s4)
    li $v0, 0xB
    bne $v1, $v0, 7f
     nop
    lbu $v0, 0xBB8($s2)
    bne $v0, $zero, 8f
     nop
7:
    jal ChaseCameraMake
     lbu $a0, 0xBB8($s2)
    jal OverheadMarkMake
     addu $a0, $s2, $zero
8:
    lbu $v0, 0xBC7($s2)
    beq $v0, $zero, 10f
     li $v0, -0x1
9:
    lw $v1, 0x1C($s2)
    beq $v1, $zero, 10f
     li $v0, -0x1
    lbu $v0, 0xBB8($s2)
    sll $v0, $v0, 2
    addu $v0, $v0, $v1
    lw $v0, 0x0($v0)
    addu $v0, $v1, $v0
    sw $v0, 0x28($s2)
    li $v0, -0x1
10:
    sb $v0, 0xBDF($s2)
    sb $v0, 0xBE0($s2)
    sb $zero, 0xBE1($s2)
    sb $zero, 0xBE2($s2)
    lbu $v1, 0x7A($s4)
    li $v0, 0x5
    bne $v1, $v0, 11f
     li $v0, 0xB
    li $v0, 0x7
    sb $v0, 0xBD2($s2)
    li $v0, 0x1E
.globl rider_choice_data_end
rider_choice_data_end:
    sb $v0, 0xBD3($s2)
    lbu $v1, 0x7A($s4)
    li $v0, 0xB
11:
    bne $v1, $v0, 19f
     li $v0, 0x1
    lbu $v1, 0xBB8($s2)
    beq $v1, $v0, 14f
     slti $v0, $v1, 0x2
    beql $v0, $zero, 12f
     li $v0, 0x2
    beq $v1, $zero, 13f
     li $v0, 0x2
    j 18f
     li $v0, 0xBB8
12:
    beq $v1, $v0, 14f
     li $v0, 0x3
    beq $v1, $v0, 15f
     li $v0, 0x3
    j 18f
     li $v0, 0xBB8
13:
    sb $v0, 0xBD2($s2)
    li $v0, 0x3
    sb $v0, 0xBD3($s2)
    j 16f
     li $v0, 0x5
14:
    li $v1, 0x1
    li $v0, 0x3
    sb $v1, 0xBD2($s2)
    sb $v0, 0xBD3($s2)
    j 17f
     sb $v1, 0xBD4($s2)
15:
    sb $v0, 0xBD2($s2)
    sb $v0, 0xBD3($s2)
    li $v0, 0x1
16:
    sb $v0, 0xBD4($s2)
17:
    li $v0, 0xBB8
18:
    sw $v0, 0xB6C($s2)
    li $v0, 0x1
19:
    lw $ra, 0x54($sp)
    lw $s6, 0x50($sp)
    lw $s5, 0x4C($sp)
    lw $s4, 0x48($sp)
    lw $s3, 0x44($sp)
    lw $s2, 0x40($sp)
    lw $s1, 0x3C($sp)
    lw $s0, 0x38($sp)
    jr $ra
     addiu $sp, $sp, 0x58
