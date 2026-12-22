# Setting the riders up for a race: their strengths, where each stands, and
# what the ending scenes change.

.set noreorder
.set noat
.set nomacro

# @routine 8008BEB0 RidersSetUp
# WHAT IT DOES: Numbers the four riders and sets up those that take part.
# HOW: A rider takes part when its takes_part is set.
# Entry: nothing. Exit: nothing.
.section .text.RidersSetUp, "ax", @progbits
.globl RidersSetUp
RidersSetUp:
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
    lb $t9, 0x13($a1)
    addiu $sp, $sp, -0x18
    li $t6, 0x1
    li $t7, 0x2
    li $t8, 0x3
    sw $ra, 0x14($sp)
    sh $zero, 0x0($a1)
    sh $t6, 0x60C($a1)
    sh $t7, 0xC18($a1)
    beq $t9, $zero, 1f
     sh $t8, 0x1224($a1)
    jal RiderSetUp
     move $a0, $a1
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
1:
    lb $t0, 0x61F($a1)
    lui $a0, %hi(riders+0x60C)
    beq $t0, $zero, 2f
     nop
    jal RiderSetUp
     addiu $a0, $a0, %lo(riders+0x60C)
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
2:
    lb $t1, 0xC2B($a1)
    lui $a0, %hi(riders+0xC18)
    beq $t1, $zero, 3f
     nop
    jal RiderSetUp
     addiu $a0, $a0, %lo(riders+0xC18)
    lui $a1, %hi(riders)
    addiu $a1, $a1, %lo(riders)
3:
    lb $t2, 0x1237($a1)
    lui $a0, %hi(riders+0x1224)
    beq $t2, $zero, 4f
     lw $ra, 0x14($sp)
    jal RiderSetUp
     addiu $a0, $a0, %lo(riders+0x1224)
    lw $ra, 0x14($sp)
4:
    addiu $sp, $sp, 0x18
    jr $ra
     nop

# @routine 8008BF5C RiderSetStrengths
# WHAT IT DOES: Works out a rider's strengths from its character and its board.
# HOW: Adds the character's row to the board's row and scales each sum. The
#   staged scenes have tables of their own.
# Entry: the rider. Exit: top_speed_own to friction_back and speed_limit.
.section .text.RiderSetStrengths, "ax", @progbits
.globl RiderSetStrengths
RiderSetStrengths:
    lui $t6, %hi(opening_scene_on)
    lbu $t6, %lo(opening_scene_on)($t6)
    lui $t7, %hi(lesson_shown)
    bne $t6, $zero, 1f
     lui $v0, %hi(board_strengths_staged)
    lbu $t7, %lo(lesson_shown)($t7)
    lui $v1, %hi(character_strengths)
    beq $t7, $zero, 2f
     addiu $v1, $v1, %lo(character_strengths)
1:
    lui $v1, %hi(character_strengths_staged)
    addiu $v0, $v0, %lo(board_strengths_staged)
    b 3f
     addiu $v1, $v1, %lo(character_strengths_staged)
2:
    lui $v0, %hi(board_strengths)
    addiu $v0, $v0, %lo(board_strengths)
3:
    lbu $t8, 0x10($a0)
    li $a3, 0x12
    multu $t8, $a3
    lbu $t0, 0x11($a0)
    mflo $t9
    addu $a1, $v1, $t9
    lh $t2, 0x0($a1)
    multu $t0, $a3
    mflo $t1
    addu $a2, $v0, $t1
    lh $t3, 0x0($a2)
    nop
    addu $t4, $t2, $t3
    sll $t5, $t4, 8
    sw $t5, 0x25C($a0)
    sw $t5, 0x314($a0)
    lh $t8, 0x2($a2)
    lh $t7, 0x2($a1)
    nop
    addu $t9, $t7, $t8
    sll $t0, $t9, 4
    sw $t0, 0x260($a0)
    lh $t2, 0x4($a2)
    lh $t1, 0x4($a1)
    nop
    addu $t3, $t1, $t2
    sll $t4, $t3, 4
    sw $t4, 0x264($a0)
    lh $t6, 0x6($a2)
    lh $t5, 0x6($a1)
    nop
    addu $t7, $t5, $t6
    sw $t7, 0x268($a0)
    lh $t9, 0x8($a2)
    lh $t8, 0x8($a1)
    nop
    addu $t0, $t8, $t9
    sll $t1, $t0, 4
    sw $t1, 0x274($a0)
    lh $t3, 0xA($a2)
    lh $t2, 0xA($a1)
    nop
    addu $t4, $t2, $t3
    sll $t5, $t4, 4
    sw $t5, 0x26C($a0)
    lh $t7, 0xC($a2)
    lh $t6, 0xC($a1)
    nop
    addu $t8, $t6, $t7
    sll $t9, $t8, 4
    sw $t9, 0x270($a0)
    lh $t1, 0xE($a2)
    lh $t0, 0xE($a1)
    nop
    addu $t2, $t0, $t1
    sll $t3, $t2, 4
    sw $t3, 0x278($a0)
    lh $t5, 0x10($a2)
    lh $t4, 0x10($a1)
    nop
    addu $t6, $t4, $t5
    sll $t7, $t6, 4
    jr $ra
     sw $t7, 0x27C($a0)

# @routine 8008C098 RiderSetUp
# WHAT IT DOES: Sets one rider up: clears its record, puts it on the start line
#   or at its place in a staged scene, and gives it the shots and items the
#   mode starts with.
# HOW: Clears everything after the first 0x1C bytes. lesson_tried picks a staged
#   place with its own heading and path, lesson_shown a demonstration: what the
#   rider holds, then its place from a table. Then finds the path piece and the
#   ground's height there, and starts the objects that go with the rider.
# Entry: the rider. Exit: nothing.
# @table 800E1910 RiderSetUp_table1
# @table 800E1934 RiderSetUp_table2
.section .text.RiderSetUp, "ax", @progbits
.globl RiderSetUp
RiderSetUp:
    addiu $sp, $sp, -0x38
    subu $v1, $a0, $a0
    sw $s0, 0x18($sp)
    addiu $a1, $v1, 0x5F0
    move $s0, $a0
    sw $ra, 0x1C($sp)
    beq $a1, $zero, 2f
     move $v0, $zero
    addiu $v1, $a0, 0x1C
1:
    addiu $v0, $v0, 0x1
    sltu $at, $v0, $a1
    sb $zero, 0x0($v1)
    bne $at, $zero, 1b
     addiu $v1, $v1, 0x1
2:
    mtc1 $zero, $f4
    addiu $t6, $s0, 0x1C
    swc1 $f4, 0x588($s0)
    sw $t6, 0x24($sp)
    jal RiderJointsInit
     move $a0, $s0
    move $a0, $s0
    jal RiderMotionStart
     li $a1, 0x1
    lui $t7, %hi(rider_count)
    lb $t7, %lo(rider_count)($t7)
    li $t2, 0x4
    bne $t2, $t7, 7f
     lui $t6, 0xFFE0                      # 0xFFE00000
    lhu $v0, 0x0($s0)
    li $t0, 0x1
    beq $v0, $zero, 3f
     lui $t8, 0xFFF4                      # 0xFFF40000
    beq $v0, $t0, 4f
     lui $t9, 0xC                         # 0x000C0000
    li $t1, 0x2
    beq $v0, $t1, 5f
     lui $t4, 0xFFDC                      # 0xFFDC0000
    li $v1, 0x3
    beq $v0, $v1, 6f
     lui $t5, 0x24                        # 0x00240000
    b 8f
     sw $t6, 0x24($s0)
3:
    b 7f
     sw $t8, 0x1C($s0)
4:
    b 7f
     sw $t9, 0x1C($s0)
5:
    b 7f
     sw $t4, 0x1C($s0)
6:
    sw $t5, 0x1C($s0)
7:
    sw $t6, 0x24($s0)
8:
    lw $t7, 0x24($sp)
    addiu $v0, $s0, 0x34
    lw $at, 0x0($t7)
    lui $t4, 0x4                         # 0x00040000
    sw $at, 0x0($v0)
    lw $t9, 0x4($t7)
    lui $t5, 0x8                         # 0x00080000
    sw $t9, 0x4($v0)
    lw $at, 0x8($t7)
    lui $t6, 0xE                         # 0x000E0000
    sw $at, 0x8($v0)
    sw $t4, 0x60($s0)
    sw $t5, 0x280($s0)
    sw $t6, 0x284($s0)
    sw $v0, 0x20($sp)
    jal RiderSetStrengths
     move $a0, $s0
    lbu $v0, 0x4($s0)
    li $v1, 0x3
    li $t0, 0x1
    li $t1, 0x2
    beq $v0, $zero, 9f
     li $t2, 0x4
    lui $t8, 0x1                         # 0x00010000
    lbu $v0, 0x4($s0)
    sw $t8, 0x274($s0)
9:
    beq $v0, $zero, 10f
     lui $t4, %hi(menu_mode)
    lbu $t7, 0x10($s0)
    li $t3, 0x5
    bne $t3, $t7, 10f
     lui $t9, 0xC                         # 0x000C0000
    sw $t9, 0x274($s0)
10:
    lbu $t4, %lo(menu_mode)($t4)
    li $t3, 0x5
    bne $t1, $t4, 11f
     lui $t8, %hi(menu_mode)
    sb $t0, 0x515($s0)
11:
    lbu $t5, 0x4($s0)
    lui $t4, %hi(course)
    bne $t5, $zero, 12f
     li $t6, 0x6
    sb $t6, 0x519($s0)
12:
    lbu $t8, %lo(menu_mode)($t8)
    nop
    bne $t0, $t8, 13f
     lui $t7, %hi(skill_game)
    lbu $t7, %lo(skill_game)($t7)
    li $t9, 0xA
    bne $t0, $t7, 13f
     nop
    sh $t9, 0x510($s0)
13:
    lh $t4, %lo(course)($t4)
    li $at, 0x9
    bne $t4, $at, 14f
     lui $t5, 0xFF43                      # 0xFF430000
    sw $t5, 0x24($s0)
14:
    lbu $t8, 0x4($s0)
    lui $t6, 0xC                         # 0x000C0000
    bne $t8, $zero, 15f
     sw $t6, 0x68($s0)
    lb $t7, 0x14($s0)
    lui $t9, %hi(replay_on)
    bne $t7, $zero, 15f
     nop
    lbu $t9, %lo(replay_on)($t9)
    nop
    bne $t9, $zero, 15f
     nop
    lw $t4, 0x27C($s0)
    lw $t5, 0x278($s0)
    lui $a0, %hi(BoardReverseInit)
    beq $t4, $t5, 15f
     addiu $a0, $a0, %lo(BoardReverseInit)
    lhu $a3, 0x0($s0)
    move $a1, $zero
    jal ObjectMakeRawWithArg
     li $a2, 0x64
    li $v1, 0x3
    li $t0, 0x1
    li $t1, 0x2
    li $t2, 0x4
    li $t3, 0x5
15:
    lui $t6, %hi(opening_scene_on)
    lbu $t6, %lo(opening_scene_on)($t6)
    lui $t7, %hi(lesson_tried)
    bne $t0, $t6, 18f
     nop
    lhu $t8, 0x0($s0)
    nop
    bne $t8, $zero, 16f
     nop
    sb $v1, 0x512($s0)
    b 17f
     sb $v1, 0x514($s0)
16:
    sb $t3, 0x512($s0)
    sb $v1, 0x514($s0)
17:
    sb $t0, 0x515($s0)
18:
    lbu $t7, %lo(lesson_tried)($t7)
    nop
    addiu $t9, $t7, -0x1
    sltiu $at, $t9, 0x9
    beq $at, $zero, 28f
     sll $t9, $t9, 2
    lui $at, %hi(RiderSetUp_table1)
    addu $at, $at, $t9
    lw $t9, %lo(RiderSetUp_table1)($at)
    nop
    jr $t9
     nop
19:
    lui $t5, 0xDB87                      # 0xDB870B2D
    lui $t6, 0xE72C                      # 0xE72C26D8
    li $t4, 0x57E
    ori $t5, $t5, 0xB2D
    ori $t6, $t6, 0x26D8
    li $t8, 0x34
    sh $t4, 0x2EC($s0)
    sw $t5, 0x1C($s0)
    sw $t6, 0x24($s0)
    b 28f
     sh $t8, 0x502($s0)
20:
    lui $t9, 0xAE2B                      # 0xAE2B01F4
    lui $t4, 0xD6C4                      # 0xD6C4D18A
    li $t7, 0xFD5
    ori $t9, $t9, 0x1F4
    ori $t4, $t4, 0xD18A
    li $t5, 0x96
    sh $t7, 0x2EC($s0)
    sw $t9, 0x1C($s0)
    sw $t4, 0x24($s0)
    b 28f
     sh $t5, 0x502($s0)
21:
    lui $t8, 0xC183                      # 0xC183C5F9
    lui $t7, 0xCE51                      # 0xCE51B844
    li $t6, 0x993
    ori $t8, $t8, 0xC5F9
    ori $t7, $t7, 0xB844
    li $t9, 0xAE
    sh $t6, 0x2EC($s0)
    sw $t8, 0x1C($s0)
    sw $t7, 0x24($s0)
    b 28f
     sh $t9, 0x502($s0)
22:
    lhu $v0, 0x0($s0)
    li $t4, 0xF7D
    beq $v0, $zero, 23f
     lui $t5, 0x8F                        # 0x008F0000
    beq $v0, $t0, 26f
     li $t9, 0x8F
    beq $v0, $t1, 24f
     li $t8, 0x102
    beq $v0, $v1, 25f
     li $t5, 0x8F
    b 28f
     nop
23:
    lui $t6, 0xFC4A                      # 0xFC4A83D8
    ori $t5, $t5, 0xC2BA
    ori $t6, $t6, 0x83D8
    sh $t4, 0x2EC($s0)
    sw $t5, 0x1C($s0)
    sw $t6, 0x24($s0)
    b 28f
     sh $t2, 0x502($s0)
24:
    lui $t7, 0x12F                       # 0x012FA8E0
    lui $t9, 0xF985                      # 0xF9850FD2
    ori $t7, $t7, 0xA8E0
    ori $t9, $t9, 0xFD2
    li $t4, 0x8
    sh $t8, 0x2EC($s0)
    sw $t7, 0x1C($s0)
    sw $t9, 0x24($s0)
    b 28f
     sh $t4, 0x502($s0)
25:
    lui $t6, 0xC2                        # 0x00C2C658
    lui $t8, 0xFA15                      # 0xFA155B82
    ori $t6, $t6, 0xC658
    ori $t8, $t8, 0x5B82
    li $t7, 0x7
    sh $t5, 0x2EC($s0)
    sw $t6, 0x1C($s0)
    sw $t8, 0x24($s0)
    b 28f
     sh $t7, 0x502($s0)
26:
    lui $t4, 0x17C                       # 0x017C2FC4
    lui $t5, 0xFA1B                      # 0xFA1B250E
    ori $t4, $t4, 0x2FC4
    ori $t5, $t5, 0x250E
    li $t6, 0x7
    sh $t9, 0x2EC($s0)
    sw $t4, 0x1C($s0)
    sw $t5, 0x24($s0)
    b 28f
     sh $t6, 0x502($s0)
27:
    lui $t7, 0xFEAF                      # 0xFEAFF7CD
    lui $t9, 0xF62C                      # 0xF62C899D
    li $t8, 0x235
    ori $t7, $t7, 0xF7CD
    ori $t9, $t9, 0x899D
    li $t4, 0xE
    sh $t8, 0x2EC($s0)
    sw $t7, 0x1C($s0)
    sw $t9, 0x24($s0)
    sh $t4, 0x502($s0)
28:
    lui $a1, %hi(lesson_shown)
    addiu $a1, $a1, %lo(lesson_shown)
    lbu $v0, 0x0($a1)
    nop
    addiu $t5, $v0, -0x1
    sltiu $at, $t5, 0xB
    beq $at, $zero, 42f
     sll $t5, $t5, 2
    lui $at, %hi(RiderSetUp_table2)
    addu $at, $at, $t5
    lw $t5, %lo(RiderSetUp_table2)($at)
    nop
    jr $t5
     nop
29:
    sb $t0, 0x512($s0)
    sb $v1, 0x514($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
30:
    sb $t1, 0x512($s0)
    sb $v1, 0x514($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
31:
    sb $v1, 0x512($s0)
    sb $v1, 0x514($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
32:
    sb $t2, 0x512($s0)
    sb $v1, 0x514($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
33:
    sb $t3, 0x512($s0)
    sb $v1, 0x514($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
34:
    sb $t0, 0x515($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
35:
    sb $t1, 0x515($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
36:
    sb $v1, 0x515($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
37:
    sb $t2, 0x515($s0)
    lbu $v0, 0x0($a1)
    b 42f
     nop
38:
    lhu $t6, 0x0($s0)
    sb $t3, 0x515($s0)
    beq $t6, $zero, 39f
     li $t8, 0x1388
    sw $t8, 0x568($s0)
39:
    lbu $v0, 0x0($a1)
    b 42f
     nop
40:
    lhu $t9, 0x0($s0)
    li $t7, 0x6
    bne $t1, $t9, 41f
     sb $t7, 0x515($s0)
    sb $v1, 0x515($s0)
41:
    sb $t0, 0x512($s0)
    sb $v1, 0x514($s0)
    lbu $v0, 0x0($a1)
    nop
42:
    beq $v0, $zero, 43f
     lui $a0, %hi(staged_places)
    lhu $t7, 0x0($s0)
    addiu $a0, $a0, %lo(staged_places)
    sll $t6, $v0, 6
    addu $t8, $a0, $t6
    sll $t9, $t7, 4
    addu $t5, $t8, $t9
    lw $at, -0x40($t5)
    lw $t4, 0x24($sp)
    nop
    sw $at, 0x0($t4)
    lw $t7, -0x3C($t5)
    nop
    sw $t7, 0x4($t4)
    lw $at, -0x38($t5)
    nop
    sw $at, 0x8($t4)
    lbu $t6, 0x0($a1)
    lhu $v1, 0x0($s0)
    sll $t4, $t6, 6
    sll $t8, $v1, 4
    addu $t5, $a0, $t4
    addu $t7, $t5, $t8
    move $v1, $t8
    lh $t8, -0x32($t7)
    nop
    sh $t8, 0x2EC($s0)
    lbu $t6, 0x0($a1)
    nop
    sll $t4, $t6, 6
    addu $t5, $a0, $t4
    addu $t7, $t5, $v1
    lh $t8, -0x34($t7)
    nop
    sh $t8, 0x502($s0)
43:
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal GroundCellFind
     nop
    sh $v0, 0x502($s0)
    lh $a0, 0x502($s0)
    lw $a1, 0x1C($s0)
    lw $a2, 0x24($s0)
    jal GroundHeight
     nop
    sw $v0, 0x20($s0)
    lui $t9, %hi(opening_scene_on)
    lbu $t9, %lo(opening_scene_on)($t9)
    lui $at, 0x4                         # 0x00040000
    bne $t9, $zero, 44f
     addu $t4, $v0, $at
    sw $t4, 0x20($s0)
44:
    lw $t7, 0x24($sp)
    lw $t5, 0x20($sp)
    lw $at, 0x0($t7)
    nop
    sw $at, 0x0($t5)
    lw $t9, 0x4($t7)
    nop
    sw $t9, 0x4($t5)
    lw $at, 0x8($t7)
    jal RandomDraw
     sw $at, 0x8($t5)
    lhu $a0, 0x0($s0)
    sb $v0, 0x518($s0)
    jal CameraSetMode
     li $a1, 0x1
    lui $t6, %hi(opening_scene_on)
    lbu $t6, %lo(opening_scene_on)($t6)
    lui $t4, %hi(menu_mode)
    bne $t6, $zero, 46f
     lw $ra, 0x1C($sp)
    lbu $t4, %lo(menu_mode)($t4)
    lui $a0, %hi(OverheadMarkAwait)
    bne $t4, $zero, 45f
     addiu $a0, $a0, %lo(OverheadMarkAwait)
    lhu $a3, 0x0($s0)
    move $a1, $zero
    jal ObjectMakeWithArg
     li $a2, 0x1
45:
    lw $ra, 0x1C($sp)
46:
    lw $s0, 0x18($sp)
    jr $ra
     addiu $sp, $sp, 0x38
.section .rodata.RiderSetUp_table1, "a", @progbits
RiderSetUp_table1:
    .word 19b
    .word 20b
    .word 20b
    .word 20b
    .word 20b
    .word 21b
    .word 22b
    .word 22b
    .word 27b
.section .rodata.RiderSetUp_table2, "a", @progbits
RiderSetUp_table2:
    .word 29b
    .word 30b
    .word 31b
    .word 32b
    .word 33b
    .word 34b
    .word 35b
    .word 36b
    .word 37b
    .word 38b
    .word 40b
